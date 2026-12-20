import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:paw_care/core/application_routes.dart';

import '../../../../../core/sources/remote/firestore_manger.dart';
import '../../../../../models/rescue_model.dart';
import 'google_map_screen.dart';

class AddRescue extends StatefulWidget {
  const AddRescue({super.key});

  @override
  State<AddRescue> createState() => _AddRescueState();
}

class _AddRescueState extends State<AddRescue> {
  static const _primary = Color(0xFF2A9D8F);
  static const _accent = Color(0xFFF4A261);
  static const _danger = Color(0xFFE76F51);
  static const _grey = Color(0xFF6B8280);
  static const _border = Color(0xFFD9ECE9);
  static const _lightGreen = Color(0xFFE0F4F1);

  final List<String> animalTypes = ['Dog', 'Cat', 'Bird', 'Other'];
  final List<String> urgencyLevels = ['Low', 'Medium', 'High'];

  int animalIndex = 0;
  int urgencyIndex = 1;

  // الفورم
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final GlobalKey<FormFieldState<Uint8List>> imageKey =
  GlobalKey<FormFieldState<Uint8List>>();

  bool isLoading = false;

  // الصورة المختارة
  Uint8List? selectedImageBytes;

  // الموقع المختار من الخريطة
  LatLng? selectedLocation;
  String? selectedAddress;
  final Geocoding geocoding = Geocoding();
  final ImagePicker picker = ImagePicker();

  late TextEditingController descController;
  late TextEditingController phoneController;

  @override
  void initState() {
    super.initState();
    descController = TextEditingController();
    phoneController = TextEditingController();
  }

  @override
  void dispose() {
    descController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // أقصى حجم للصورة (Firestore حده 1MiB للـ document، والـ base64 بيزوّد ~33%)
  static const int _maxImageBytes = 600 * 1024;

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // بيصغّر أي صورة تلقائياً (أي حجم وأي نوع) لحد ما تدخل تحت الحد المسموح
  Future<Uint8List> _compressToLimit(Uint8List original) async {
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

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await picker.pickImage(source: source);
      if (image == null) return;

      // readAsBytes بتشتغل على الويب والموبايل (من غير dart:io)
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
      setState(() {
        selectedImageBytes = bytes;
      });
      // علشان رسالة الخطأ تختفي بعد ما يختار صورة
      imageKey.currentState?.didChange(bytes);
    } catch (e, st) {
      if (mounted) setState(() => isLoading = false);
      debugPrint('PICK IMAGE ERROR: $e');
      debugPrint('$st');
      _showMessage('Could not load the image: $e');
    }
  }

  Future<void> pickLocation() async {
    final result = await Navigator.pushNamed(
      context,
      ApplicationRoutes.GoogleMapScreen,
    ) as LatLng?;
    if (result == null || !mounted) return;

    setState(() {
      selectedLocation = result;
      selectedAddress = 'Loading address...';
    });

    try {
      final places = await geocoding.placemarkFromCoordinates(
        result.latitude,
        result.longitude,
      );
      final p = places.first;
      final address = [p.street, p.locality, p.administrativeArea]
          .whereType<String>()
          .where((e) => e.isNotEmpty)
          .join(', ');
      if (mounted) {
        setState(() =>
        selectedAddress = address.isEmpty ? 'Unknown address' : address);
      }
    } catch (_) {
      if (mounted) setState(() => selectedAddress = 'Address not found');
    }
  }

  void showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> submitRescue() async {
    final bool isValid = formKey.currentState!.validate();

    // لو أي حقل إجباري فاضي: وقّف ومتحفظش حاجة
    if (!isValid ||
        selectedImageBytes == null ||
        descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final String imageBase64 = base64Encode(selectedImageBytes!);

      final String phone = phoneController.text.trim();
      final user = FirebaseAuth.instance.currentUser;

      final rescue = RescueModel(
        userId: user?.uid,
        reporterName: user?.displayName,
        animalType: animalTypes[animalIndex],
        description: descController.text.trim(),
        urgency: urgencyLevels[urgencyIndex],
        status: 'Reported',
        latitude: selectedLocation?.latitude,
        longitude: selectedLocation?.longitude,
        phone: phone.isEmpty ? null : phone, // الرقم اختياري
        imageUrl: imageBase64,
        createdAt: Timestamp.now(),
      );

      await FirestoreManger.addRescue(rescue);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report submitted successfully')),
      );
      Navigator.pop(context);
    } on FirebaseException catch (e, stackTrace) {
      debugPrint('FIREBASE ERROR [${e.code}]: ${e.message}');
      debugPrint('$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Firebase error [${e.code}]: ${e.message}')),
      );
    } catch (e, stackTrace) {
      // بيطبع الخطأ كامل مع المكان بالظبط في الـ Console (F12 في كروم)
      debugPrint('submitRescue error: $e');
      debugPrint('$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong: $e')),
      );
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
                    // الصورة (إجباري)
                    FormField<Uint8List>(
                      key: imageKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (_) =>
                      selectedImageBytes == null ? 'Please upload a photo' : null,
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

                    _label('Animal Type'),
                    DefaultTabController(
                      length: animalTypes.length,
                      initialIndex: animalIndex,
                      child: TabBar(
                        onTap: (value) {
                          animalIndex = value;
                          setState(() {});
                        },
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        indicator: const BoxDecoration(),
                        dividerHeight: 0,
                        overlayColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                        labelPadding: EdgeInsets.symmetric(horizontal: 4.w),
                        tabs: [
                          for (int i = 0; i < animalTypes.length; i++)
                            _animalType(
                              animalTypes[i],
                              selected: animalIndex == i,
                            ),
                        ],
                      ),
                    ),

                    // الوصف (إجباري)
                    _label('Situation Description'),
                    TextFormField(
                      controller: descController,
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please describe the situation';
                        }
                        return null;
                      },
                      decoration: _inputDecoration(
                        'Describe what you see — injuries, behavior, number of animals...',
                      ),
                    ),

                    _label('Urgency Level'),
                    DefaultTabController(
                      length: urgencyLevels.length,
                      initialIndex: urgencyIndex,
                      child: TabBar(
                        onTap: (value) {
                          urgencyIndex = value;
                          setState(() {});
                        },
                        indicator: const BoxDecoration(),
                        dividerHeight: 0,
                        overlayColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                        labelPadding: EdgeInsets.symmetric(horizontal: 4.w),
                        tabs: [
                          for (int i = 0; i < urgencyLevels.length; i++)
                            _urgency(
                              urgencyLevels[i],
                              selected: urgencyIndex == i,
                            ),
                        ],
                      ),
                    ),

                    _label('Location'),
                    _location(),

                    // الرقم (اختياري، من غير validator)
                    _label('Your Phone Number (optional)'),
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration('+20 10 0000 0000'),
                    ),
                    SizedBox(height: 16.h),

                    _submitButton(),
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
          colors: [_danger, Color(0xFFC94A30)],
        ),
      ),
      child: Column(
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
                  'Report an Animal',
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
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time, size: 16.r, color: Colors.white),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'Submit quickly — every minute matters for rescue cases',
                    style: TextStyle(fontSize: 12.sp, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadPhoto({bool hasError = false}) {
    return InkWell(
      onTap: showImageSourceSheet,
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
              'Upload Photo',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: _primary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Take a photo or choose from gallery',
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

  Widget _urgency(String text, {bool selected = false}) {
    return Tab(
      child: Container(
        width: double.infinity,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF1E8) : Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: selected ? _accent : _border),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
            color: selected ? _accent : _grey,
          ),
        ),
      ),
    );
  }

  Widget _location() {
    return InkWell(
      onTap: pickLocation,
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: _lightGreen,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            Icon(Icons.location_on_outlined, size: 20.r, color: _primary),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selectedLocation == null
                        ? 'Choose location on map'
                        : 'Location selected',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: _primary,
                    ),
                  ),
                  Text(
                    selectedAddress ?? 'Tap to open the map',
                    style: TextStyle(fontSize: 11.sp, color: _grey),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.circle,
              size: 8.r,
              color: selectedLocation == null
                  ? _grey
                  : const Color(0xFF57CC99),
            ),
          ],
        ),
      ),
    );
  }

  Widget _submitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : submitRescue,
        icon: isLoading
            ? SizedBox(
          width: 18.r,
          height: 18.r,
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : Icon(Icons.favorite_border, size: 18.r),
        label: Text(
          'Submit Rescue Report',
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _danger,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _danger.withOpacity(0.6),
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