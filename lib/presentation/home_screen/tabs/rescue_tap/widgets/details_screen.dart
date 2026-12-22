import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:geocoding/geocoding.dart';

import '../../../../../models/rescue_model.dart';
import '../../../../../source/remote/firestore_manger.dart';
import '../../chat_tab/chat_manger.dart';

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key});

  static const _primary = Color(0xFF2A9D8F);
  static const _accent = Color(0xFFF4A261);
  static const _danger = Color(0xFFE76F51);
  static const _grey = Color(0xFF6B8280);
  static const _lightGreen = Color(0xFFE0F4F1);

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  // البلاغ اللي جاي من Navigator.pushNamed(arguments: ...)
  RescueModel? rescue;
  Uint8List? imageBytes;

  // اسم المكان (بعد تحويل الإحداثيات)
  String? address;
  bool loadingAddress = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (rescue != null) return; // اتحمّل قبل كده

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is RescueModel) {
      rescue = args;
      imageBytes = _decodeImage(args.imageUrl);

      if (hasLocation) {
        loadingAddress = true;
        _loadAddress();
      }
    }
  }

  Uint8List? _decodeImage(String? data) {
    try {
      if (data == null || data.isEmpty) return null;
      return base64Decode(data);
    } catch (_) {
      return null;
    }
  }

  // تحويل الـ lat/lng لاسم مكان
  Future<void> _loadAddress() async {
    try {
      final places = await Geocoding().placemarkFromCoordinates(
        rescue!.latitude!,
        rescue!.longitude!,
      );
      if (places.isEmpty) return;

      final p = places.first;
      final parts = <String?>[
        p.street,
        p.subLocality,
        p.locality,
        p.administrativeArea,
      ]
          .whereType<String>()
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();

      if (mounted && parts.isNotEmpty) {
        setState(() => address = parts.join(', '));
      }
    } catch (_) {
      // لو فشل (مفيش نت مثلاً) هنعرض الإحداثيات
    } finally {
      if (mounted) setState(() => loadingAddress = false);
    }
  }

  // ====== البيانات الجاهزة للعرض ======
  String get animalType => rescue?.animalType ?? 'Animal';
  String get status => rescue?.status ?? 'Reported';
  String get urgency => rescue?.urgency ?? 'Medium';
  String get description => rescue?.description ?? '';

  String get reporterName {
    final name = rescue?.reporterName;
    return (name == null || name.trim().isEmpty) ? 'Anonymous' : name;
  }

  bool get hasLocation => rescue?.latitude != null && rescue?.longitude != null;

  String get locationText {
    if (!hasLocation) return 'Location not available';
    if (address != null && address!.isNotEmpty) return address!;
    if (loadingAddress) return 'Loading location...';
    return 'Lat ${rescue!.latitude!.toStringAsFixed(4)} / '
        'Lng ${rescue!.longitude!.toStringAsFixed(4)}';
  }

  // "5m ago" / "2h ago" / "3d ago"
  String get timeAgo {
    final Timestamp? c = rescue?.createdAt;
    if (c == null) return '';
    final diff = DateTime.now().difference(c.toDate());
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  // الحذف يظهر لصاحب البلاغ بس
  bool get canDelete {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid != null && uid == rescue?.userId;
  }

  Color get _urgencyColor {
    switch (urgency) {
      case 'High':
        return DetailsScreen._danger;
      case 'Medium':
        return DetailsScreen._accent;
      default:
        return DetailsScreen._primary;
    }
  }

  String get _initials {
    final parts = reporterName.trim().split(RegExp(r'\s+'));
    final first = parts.first.isNotEmpty ? parts.first[0] : '?';
    final second = parts.length > 1 && parts[1].isNotEmpty ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }

  // ====== اللوجيك ======

  Future<void> onChat() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    final receiverId = rescue?.userId;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    if (receiverId == null || receiverId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Owner information is unavailable')),
      );
      return;
    }

    if (currentUser.uid == receiverId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This is your own report')),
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

  void onDelete() {
    if (rescue != null) {
      FirestoreManger.deleteRescuePost(rescue!.id!);
    }
  }

  // ====== Zoom ======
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
              child: Center(child: Image.memory(bytes, fit: BoxFit.contain)),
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

  // ====== تأكيد الحذف ======
  Future<void> _confirmDelete(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete report?'),
        content: const Text(
          'This report will be permanently deleted. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: DetailsScreen._danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) onDelete();
  }

  @override
  Widget build(BuildContext context) {
    // لو الشاشة اتفتحت من غير arguments
    if (rescue == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('No report data')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F9F8),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _hero(context),
            Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                children: [
                  _urgencyBanner(),
                  SizedBox(height: 14.h),
                  _card(
                    title: 'Incident Details',
                    child: Text(
                      description,
                      style: TextStyle(
                        fontSize: 13.sp,
                        height: 1.5,
                        color: DetailsScreen._grey,
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  _card(title: 'Location', child: _locationBox()),
                  SizedBox(height: 14.h),
                  _reporterRow(),
                  if (canDelete) ...[
                    SizedBox(height: 20.h),
                    _deleteButton(context),
                  ],
                  SizedBox(height: 10.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hero(BuildContext context) {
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
              Image.memory(bytes, fit: BoxFit.cover)
            else
              Container(
                color: DetailsScreen._lightGreen,
                child: Icon(Icons.pets,
                    size: 48.r, color: DetailsScreen._primary),
              ),

            // تدرج غامق علشان النص يتقري
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black26, Colors.transparent, Colors.black54],
                ),
              ),
            ),

            Positioned(
              top: MediaQuery.paddingOf(context).top + 8.h,
              left: 16.w,
              child: IconButton(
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
            ),

            // أيقونة تلميح للـ zoom
            if (bytes != null)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 8.h,
                right: 16.w,
                child: Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(Icons.zoom_in, size: 20.r, color: Colors.white),
                ),
              ),

            Positioned(
              left: 18.w,
              right: 18.w,
              bottom: 16.h,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Stray $animalType',
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          locationText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                          TextStyle(fontSize: 12.sp, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    padding:
                    EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E8),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: DetailsScreen._danger,
                      ),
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

  Widget _urgencyBanner() {
    final color = _urgencyColor;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, size: 8.r, color: color),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              '$urgency Urgency Case',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          Text(timeAgo,
              style: TextStyle(fontSize: 11.sp, color: DetailsScreen._grey)),
        ],
      ),
    );
  }

  Widget _card({required String title, required Widget child}) {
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
            title,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }

  Widget _locationBox() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 12.w),
      decoration: BoxDecoration(
        color: DetailsScreen._lightGreen,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Icon(Icons.location_on, size: 30.r, color: Colors.pink),
          SizedBox(height: 6.h),
          Text(
            locationText,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: DetailsScreen._primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reporterRow() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22.r,
            backgroundColor: DetailsScreen._lightGreen,
            child: Text(
              _initials,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: DetailsScreen._primary,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reported by $reporterName',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(timeAgo,
                    style:
                    TextStyle(fontSize: 11.sp, color: DetailsScreen._grey)),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onChat,
            icon: Icon(Icons.chat_bubble_outline, size: 16.r),
            label: Text(
              'Chat',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
            ),
            style: TextButton.styleFrom(
              backgroundColor: DetailsScreen._lightGreen,
              foregroundColor: DetailsScreen._primary,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _deleteButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _confirmDelete(context),
        icon: Icon(Icons.delete_outline, size: 20.r),
        label: Text(
          'Delete Report',
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: DetailsScreen._danger,
          side: const BorderSide(color: DetailsScreen._danger),
          padding: EdgeInsets.symmetric(vertical: 14.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
      ),
    );
  }
}