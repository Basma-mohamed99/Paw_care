import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:image_picker/image_picker.dart';

// عدّل المسارات دي حسب مكان الملف عندك
import '../../../../../core/sources/remote/firestore_manger.dart';
import '../../../../../models/adopation_model.dart';

class AddPetAdoptation extends StatefulWidget {
  const AddPetAdoptation({super.key});

  @override
  State<AddPetAdoptation> createState() => _AddPetAdoptationState();
}

class _AddPetAdoptationState extends State<AddPetAdoptation> {
  static const _primary = Color(0xFF2A9D8F);
  static const _success = Color(0xFF57CC99);
  static const _grey = Color(0xFF6B8280);
  static const _border = Color(0xFFD9ECE9);
  static const _lightGreen = Color(0xFFE0F4F1);

  // أقصى حجم للصورة (قبل base64). Firestore حده 1MiB للـ document كله،
  // والـ base64 بيزوّد الحجم ~33% فبنسيب هامش أمان.
  static const int _maxImageBytes = 600 * 1024;

  // القوائم + الاندكس اللي بيسجل التاب المختار
  final List<String> animalTypes = ['Dog', 'Cat', 'Bird', 'Other'];
  final List<String> genders = ['Male', 'Female', 'Unknown'];

  int animalIndex = 0;
  int genderIndex = 0;

  bool isHealthChecked = true;
  bool isLoading = false;

  // الفورم
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final GlobalKey<FormFieldState<Uint8List>> imageKey =
  GlobalKey<FormFieldState<Uint8List>>();

  // الصورة (bytes علشان تشتغل على الويب والموبايل)
  Uint8List? selectedImageBytes;
  final ImagePicker picker = ImagePicker();

  late final TextEditingController nameController;
  late final TextEditingController breedController;
  late final TextEditingController ageController;
  late final TextEditingController locationController;
  late final TextEditingController aboutController;
  late final TextEditingController phoneController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    breedController = TextEditingController();
    ageController = TextEditingController();
    locationController = TextEditingController();
    aboutController = TextEditingController();
    phoneController = TextEditingController();
  }

  @override
  void dispose() {
    nameController.dispose();
    breedController.dispose();
    ageController.dispose();
    locationController.dispose();
    aboutController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // بيصغّر أي صورة تلقائياً (أي حجم وأي نوع) لحد ما تدخل تحت الحد المسموح
  Future<Uint8List> _compressToLimit(Uint8List original) async {
    // محاولات متدرجة: كل مرة بنصغّر الأبعاد والجودة أكتر
    const attempts = [
      (size: 1000, quality: 80),
      (size: 800, quality: 70),
      (size: 600, quality: 60),
      (size: 500, quality: 45),
      (size: 400, quality: 35),
      (size: 300, quality: 25),
    ];

    Uint8List? best;
    for (final a in attempts) {
      final result = await FlutterImageCompress.compressWithList(
        original,
        minWidth: a.size,
        minHeight: a.size,
        quality: a.quality,
        format: CompressFormat.jpeg,
      );
      best = result;
      debugPrint(
          'Compress ${a.size}px q${a.quality}: ${(result.lengthInBytes / 1024).round()} KB');
      if (result.lengthInBytes <= _maxImageBytes) return result;
    }
    return best!;
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
      );
      if (image == null) return;

      final original = await image.readAsBytes();
      debugPrint(
          'Picked image size: ${(original.lengthInBytes / 1024).round()} KB');

      if (mounted) setState(() => isLoading = true);
      final bytes = await _compressToLimit(original);
      if (mounted) setState(() => isLoading = false);

      if (bytes.lengthInBytes > _maxImageBytes) {
        _showMessage('Could not shrink this image enough. Try another one.');
        return;
      }

      if (!mounted) return;
      setState(() => selectedImageBytes = bytes);
      // علشان رسالة الخطأ تختفي بعد ما يختار صورة
      imageKey.currentState?.didChange(bytes);
    } catch (e, st) {
      if (mounted) setState(() => isLoading = false);
      debugPrint('PICK IMAGE ERROR: $e');
      debugPrint('$st');
      _showMessage('Could not load the image: $e');
    }
  }

  String? _required(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  Future<void> publish() async {
    final bool isValid = formKey.currentState!.validate();

    if (!isValid) {
      _showMessage('Please fill in all required fields');
      return;
    }

    setState(() => isLoading = true);

    try {
      // الصورة بتتحول لنص base64 علشان تتخزن في Firestore في حقل imageUrl
      final String imageBase64 = base64Encode(selectedImageBytes!);
      debugPrint('base64 size: ${(imageBase64.length / 1024).round()} KB');

      // حد Firestore للـ document هو 1MiB تقريباً
      if (imageBase64.length > 800 * 1024) {
        _showMessage('Image is too large to upload. Please choose a smaller one.');
        return;
      }

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _showMessage('You must be signed in to publish a listing');
        return;
      }

      final adoption = AdopationModel(
        userId: user.uid,
        ownerName: user.displayName,
        name: nameController.text.trim(),
        animalType: animalTypes[animalIndex],
        breed: breedController.text.trim(),
        age: ageController.text.trim(),
        gender: genders[genderIndex],
        isVaccinated: isHealthChecked,
        location: locationController.text.trim(),
        about: aboutController.text.trim(),
        phone: phoneController.text.trim(),
        imageUrl: imageBase64,
        createdAt: Timestamp.now(),
      );

      await FirestoreManger.addAdoption(adoption);

      if (!mounted) return;
      _showMessage('Listing published successfully');
      Navigator.pop(context);
    } on FirebaseException catch (e, st) {
      debugPrint('FIREBASE ERROR [${e.code}]: ${e.message}');
      debugPrint('$st');
      _showMessage('Firebase error [${e.code}]: ${e.message}');
    } catch (e, st) {
      debugPrint('PUBLISH ERROR: $e');
      debugPrint('$st');
      _showMessage('Something went wrong: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F9F8),
      body: Column(
        children: [
          _header(context),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(18.r),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // الصور (إجباري)
                    FormField<Uint8List>(
                      key: imageKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (_) => selectedImageBytes == null
                          ? 'Please add a photo of the pet'
                          : null,
                      builder: (state) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _uploadPhoto(hasError: state.hasError),
                          if (state.hasError)
                            Padding(
                              padding: EdgeInsets.only(top: 6.h, left: 12.w),
                              child: Text(
                                state.errorText!,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.red.shade700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    _label('Pet Name'),
                    TextFormField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      validator: (v) => _required(v, 'Please enter the pet name'),
                      decoration: _inputDecoration('e.g. Milo'),
                    ),

                    _label('Animal Type'),
                    DefaultTabController(
                      length: animalTypes.length,
                      initialIndex: animalIndex,
                      child: TabBar(
                        onTap: (value) => setState(() => animalIndex = value),
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        padding: EdgeInsets.zero,
                        indicator: const BoxDecoration(),
                        dividerHeight: 0,
                        overlayColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                        labelPadding: EdgeInsets.only(right: 8.w),
                        tabs: [
                          for (int i = 0; i < animalTypes.length; i++)
                            _animalType(
                              animalTypes[i],
                              selected: animalIndex == i,
                            ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _labelText('Breed'),
                              TextFormField(
                                controller: breedController,
                                validator: (v) =>
                                    _required(v, 'Enter the breed'),
                                decoration: _inputDecoration('Breed or mix'),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _labelText('Age'),
                              TextFormField(
                                controller: ageController,
                                validator: (v) => _required(v, 'Enter the age'),
                                decoration: _inputDecoration('e.g. 2 years'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    _label('Gender'),
                    DefaultTabController(
                      length: genders.length,
                      initialIndex: genderIndex,
                      child: TabBar(
                        onTap: (value) => setState(() => genderIndex = value),
                        padding: EdgeInsets.zero,
                        indicator: const BoxDecoration(),
                        dividerHeight: 0,
                        overlayColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                        labelPadding: EdgeInsets.symmetric(horizontal: 4.w),
                        tabs: [
                          for (int i = 0; i < genders.length; i++)
                            _gender(genders[i], selected: genderIndex == i),
                        ],
                      ),
                    ),

                    _label('Health Status'),
                    _healthStatus(),

                    _label('Location'),
                    TextFormField(
                      controller: locationController,
                      validator: (v) => _required(v, 'Please enter the location'),
                      decoration: _inputDecoration('City, district'),
                    ),

                    _label('About the Pet'),
                    TextFormField(
                      controller: aboutController,
                      maxLines: 5,
                      validator: (v) =>
                          _required(v, 'Please describe the pet'),
                      decoration: _inputDecoration(
                        'Describe the pet\'s personality, needs, and ideal home...',
                      ),
                    ),

                    _label('Contact Number'),
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Please enter a contact number';
                        }
                        final digits = v.replaceAll(RegExp(r'\D'), '');
                        if (digits.length < 7) {
                          return 'Enter a valid phone number';
                        }
                        return null;
                      },
                      decoration: _inputDecoration('+20 10 0000 0000'),
                    ),
                    SizedBox(height: 20.h),

                    _publishButton(),
                    SizedBox(height: 10.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        18.w,
        MediaQuery.paddingOf(context).top + 16.h,
        18.w,
        20.h,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_primary, Color(0xFF21867A)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.maybePop(context),
                icon: Icon(Icons.chevron_left, size: 24.r),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white24,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  'List a Pet for Adoption',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Text(
            'Share clear and accurate details to help the pet find the right home.',
            style: TextStyle(fontSize: 12.sp, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _uploadPhoto({bool hasError = false}) {
    return InkWell(
      onTap: pickImage,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        width: double.infinity,
        height: 150.h,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _lightGreen,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: hasError ? Colors.red.shade700 : _border,
          ),
        ),
        child: selectedImageBytes == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, size: 32.r, color: _primary),
            SizedBox(height: 8.h),
            Text(
              'Add Pet Photos',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: _primary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Choose clear photos from your gallery',
              style: TextStyle(fontSize: 11.sp, color: _grey),
            ),
          ],
        )
            : Image.memory(selectedImageBytes!, fit: BoxFit.cover),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: EdgeInsets.only(top: 16.h, bottom: 8.h),
      child: _labelText(text),
    );
  }

  Widget _labelText(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
          color: _grey,
        ),
      ),
    );
  }

  Widget _animalType(String text, {bool selected = false}) {
    return Tab(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: selected ? _lightGreen : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: selected ? _primary : _border),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
            color: selected ? _primary : _grey,
          ),
        ),
      ),
    );
  }

  Widget _gender(String text, {bool selected = false}) {
    return Tab(
      child: Container(
        width: double.infinity,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: selected ? _lightGreen : Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: selected ? _primary : _border),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
            color: selected ? _primary : _grey,
          ),
        ),
      ),
    );
  }

  Widget _healthStatus() {
    return InkWell(
      onTap: () => setState(() => isHealthChecked = !isHealthChecked),
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: isHealthChecked ? const Color(0xFFE6F7EE) : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: isHealthChecked ? _success : _border),
        ),
        child: Row(
          children: [
            Container(
              width: 22.r,
              height: 22.r,
              decoration: BoxDecoration(
                color: isHealthChecked ? _success : Colors.white,
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(color: isHealthChecked ? _success : _border),
              ),
              child: isHealthChecked
                  ? Icon(Icons.check, size: 16.r, color: Colors.white)
                  : null,
            ),
            SizedBox(width: 10.w),
            Text(
              'Vaccinated and health checked',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: isHealthChecked ? const Color(0xFF2F7D57) : _grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _publishButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : publish,
        icon: isLoading
            ? SizedBox(
          width: 18.r,
          height: 18.r,
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : Icon(Icons.add, size: 20.r),
        label: Text(
          'Publish Adoption Listing',
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _primary.withOpacity(0.6),
          disabledForegroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 14.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: _border),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: Colors.red.shade700),
    );

    return InputDecoration(
      hintText: hint,
      hintMaxLines: 3,
      hintStyle: TextStyle(fontSize: 13.sp, color: _grey),
      errorStyle: TextStyle(fontSize: 11.sp),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.all(14.r),
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: _primary),
      ),
      errorBorder: errorBorder,
      focusedErrorBorder: errorBorder,
    );
  }
}