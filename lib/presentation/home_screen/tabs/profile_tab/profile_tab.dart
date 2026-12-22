import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:paw_care/core/app_colors.dart';
import 'package:paw_care/provider/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:zego_zimkit/zego_zimkit.dart';

import '../../../../core/application_routes.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  static const _lightTeal = Color(0xFFE0F2EF);
  static const _dark = Color(0xFF16302E);
  static const _grey = Color(0xFF7A8B89);
  static const _bg = Color(0xFFF4F9F8);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).getUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<UserProvider>(context, listen: true);
    final user = provider.user;

    final firstName = user?.firstName ?? '';
    final lastName = user?.lastName ?? '';
    final fullName = '$firstName $lastName'.trim();
    final email = user?.email ?? '';
    final initial = firstName.isNotEmpty ? firstName[0].toUpperCase() : '?';

    return Container(
      color: _bg,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                _buildHeader(),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -70.h,
                  child: Center(child: _buildAvatar(initial)),
                ),
              ],
            ),
            SizedBox(height: 90.h),
            _buildInfoCard(user == null, fullName, email),
            SizedBox(height: 24.h),
            _buildLogoutButton(),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.mintgreen,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(36.r),
        ),
      ),
      padding: EdgeInsets.only(bottom: 90.h),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
          child: Center(
            child: Text(
              'My Profile',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 24.sp,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(String initial) {
    return Container(
      width: 120.r,
      height: 120.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: _lightTeal, width: 5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Container(
        width: 96.r,
        height: 96.r,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.mintgreen,
        ),
        child: Text(
          initial,
          style: TextStyle(
            color: Colors.white,
            fontSize: 44.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(bool loading, String fullName, String email) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: loading
          ? const Center(
        child: CircularProgressIndicator(color: AppColors.mintgreen),
      )
          : Column(
        children: [
          Text(
            fullName,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _dark,
              fontWeight: FontWeight.w800,
              fontSize: 22.sp,
            ),
          ),
          SizedBox(height: 14.h),
          Container(
            padding:
            EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: _lightTeal,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.email_outlined,
                    color: AppColors.mintgreen, size: 18.sp),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _grey,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: SizedBox(
        width: double.infinity,
        height: 54.h,
        child: OutlinedButton.icon(
          onPressed: logout,
          icon: Icon(Icons.logout, color: Colors.redAccent, size: 22.sp),
          label: Text(
            'Logout',
            style: TextStyle(
              color: Colors.redAccent,
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: Colors.redAccent, width: 1.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.r),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> logout() async {
    try {
      // Logout from ZEGO
      await ZIMKit().disconnectUser();

      // Logout from Firebase
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        ApplicationRoutes.loginScreen,
            (route) => false,
      );
    } catch (e) {
      debugPrint('Logout Error: $e');
    }
  }
}