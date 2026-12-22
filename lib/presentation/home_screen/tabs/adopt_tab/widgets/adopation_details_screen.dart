
import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:paw_care/presentation/home_screen/tabs/chat_tab/chat_manger.dart';

import '../../../../../models/adopation_model.dart';
import '../../../../../source/remote/firestore_manger.dart';

class AdopationDetailsScreen extends StatefulWidget {
  const AdopationDetailsScreen({super.key});

  static const _primary = Color(0xFF2A9D8F);
  static const _success = Color(0xFF57CC99);
  static const _danger = Color(0xFFE76F51);
  static const _grey = Color(0xFF6B8280);
  static const _lightGreen = Color(0xFFE0F4F1);

  @override
  State<AdopationDetailsScreen> createState() =>
      _AdopationDetailsScreenState();
}

class _AdopationDetailsScreenState
    extends State<AdopationDetailsScreen> {

  AdopationModel? pet;
  Uint8List? imageBytes;
  bool isFavorite = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (pet != null) return;

    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is AdopationModel) {
      pet = args;
      imageBytes = _decodeImage(args.imageUrl);
    }
  }

  Uint8List? _decodeImage(String data) {
    if (data.isEmpty) return null;

    try {
      return base64Decode(data);
    } catch (e) {
      return null;
    }
  }

  // Chat
  // Open chat with pet owner
  Future<void> onChat() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    final receiverId = pet?.userId;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    if (receiverId == null || receiverId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Owner information is unavailable'),
        ),
      );
      return;
    }

    if (currentUser.uid == receiverId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This is your own listing')),
      );
      return;
    }

    try {
      await ChatManager.openChat(
        context: context,
        receiverId: receiverId,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open chat: $e')),
      );
    }
  }



  // Check if current user owns this post
  bool get canDelete {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid != null && uid == pet?.userId;
  }

  // Delete post
  Future<void> onDelete() async {
    final id = pet?.id;

    if (id == null || id.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot delete: missing listing id'),
        ),
      );
      return;
    }

    try {
      await FirestoreManger.deleteAdoptionPost(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Listing deleted')),
      );

      Navigator.pop(context);
    } catch (e, st) {
      debugPrint('DELETE ERROR: $e');
      debugPrint('$st');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete: $e')),
      );
    }
  }

  // Confirm delete
  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete listing?'),
        content: const Text(
          'This listing will be permanently deleted. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: AdopationDetailsScreen._danger,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await onDelete();
    }
  }

  // Image zoom
  void _openZoom(BuildContext context) {
    final bytes = imageBytes;

    if (bytes == null) return;

    showDialog(
      context: context,
      barrierColor: Colors.black,
      builder: (_) => Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: Center(
                child: Image.memory(
                  bytes,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(12.r),
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, size: 24.r),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white24,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = pet;

    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text('No pet data'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F9F8),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _hero(context, p),

                  Padding(
                    padding: EdgeInsets.all(16.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _infoCard('Age', p.age),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: _infoCard('Gender', p.gender),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: _infoCard('Type', p.animalType),
                            ),
                          ],
                        ),

                        if (p.isVaccinated)
                          Column(
                            children: [
                              SizedBox(height: 14.h),
                              _vaccinatedBanner(),
                            ],
                          ),

                        SizedBox(height: 14.h),

                        // Location
                        _locationCard(p),

                        SizedBox(height: 14.h),

                        _aboutCard(p),

                        if (canDelete)
                          Column(
                            children: [
                              SizedBox(height: 20.h),
                              _deleteButton(context),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          _bottomBar(),
        ],
      ),
    );
  }

  // Hero section
  Widget _hero(BuildContext context, AdopationModel p) {
    final bytes = imageBytes;

    return GestureDetector(
      onTap: () => _openZoom(context),
      child: SizedBox(
        height: 270.h,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (bytes != null)
              Image.memory(
                bytes,
                fit: BoxFit.cover,
              )
            else
              Container(
                color: AdopationDetailsScreen._lightGreen,
                child: Icon(
                  Icons.pets,
                  size: 48.r,
                  color: AdopationDetailsScreen._primary,
                ),
              ),

            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black26,
                    Colors.transparent,
                    Colors.black54,
                  ],
                ),
              ),
            ),

            // Back button
            Positioned(
              top: MediaQuery.paddingOf(context).top + 8.h,
              left: 16.w,
              child: IconButton(
                onPressed: () => Navigator.maybePop(context),
                icon: Icon(
                  Icons.chevron_left,
                  size: 24.r,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black38,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
            ),

            // Favorite button

            // Pet name and breed
            Positioned(
              left: 18.w,
              right: 18.w,
              bottom: 16.h,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    p.name,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    p.breed,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Information card
  Widget _infoCard(String label, String value) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 14.h,
        horizontal: 8.w,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: AdopationDetailsScreen._grey,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  // Vaccinated banner
  Widget _vaccinatedBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F7EE),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 20.r,
            color: AdopationDetailsScreen._success,
          ),
          SizedBox(width: 10.w),
          Text(
            'Vaccinated',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2F7D57),
            ),
          ),
        ],
      ),
    );
  }

  // Location card
  Widget _locationCard(AdopationModel p) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Location',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(
                Icons.location_on,
                size: 20.r,
                color: AdopationDetailsScreen._primary,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  p.location.trim().isEmpty
                      ? 'Location not available'
                      : p.location,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AdopationDetailsScreen._grey,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // About card
  Widget _aboutCard(AdopationModel p) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About ${p.name}',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            p.about,
            style: TextStyle(
              fontSize: 13.sp,
              height: 1.5,
              color: AdopationDetailsScreen._grey,
            ),
          ),
        ],
      ),
    );
  }

  // Delete button
  Widget _deleteButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _confirmDelete(context),
        icon: Icon(
          Icons.delete_outline,
          size: 20.r,
        ),
        label: Text(
          'Delete Listing',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AdopationDetailsScreen._danger,
          side: const BorderSide(
            color: AdopationDetailsScreen._danger,
          ),
          padding: EdgeInsets.symmetric(vertical: 14.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
      ),
    );
  }

  // Bottom chat bar
  Widget _bottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16.w,
        12.h,
        16.w,
        MediaQuery.paddingOf(context).bottom + 12.h,
      ),
      color: const Color(0xFFF4F9F8),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: onChat,
          icon: Icon(
            Icons.chat_bubble_outline,
            size: 18.r,
          ),
          label: Text(
            'Chat',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: AdopationDetailsScreen._lightGreen,
            foregroundColor: AdopationDetailsScreen._primary,
            padding: EdgeInsets.symmetric(vertical: 14.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
        ),
      ),
    );
  }
}
