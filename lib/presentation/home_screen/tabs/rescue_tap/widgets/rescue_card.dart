import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:paw_care/core/application_routes.dart';
import 'package:paw_care/models/rescue_model.dart';

class RescueCard extends StatefulWidget {
  final RescueModel rescueModel;

  const RescueCard({
    super.key,
    required this.rescueModel,
  });

  static const _primary = Color(0xFF2A9D8F);
  static const _danger = Color(0xFFE76F51);
  static const _grey = Color(0xFF6B8280);
  static const _border = Color(0xFFD9ECE9);
  static const _lightGreen = Color(0xFFE0F4F1);
  static const _lightPeach = Color(0xFFFDE9E2);

  @override
  State<RescueCard> createState() => _RescueCardState();
}

class _RescueCardState extends State<RescueCard> {
  @override
  Widget build(BuildContext context) {
    String title = widget.rescueModel.animalType ?? 'Animal';
    String status = widget.rescueModel.status ?? 'Reported';
    String urgency = widget.rescueModel.urgency ?? 'Normal';
    String reporter = widget.rescueModel.reporterName ?? 'Unknown';
    String description = widget.rescueModel.description ?? '';
    String phone = widget.rescueModel.phone ?? '';
    String image = widget.rescueModel.imageUrl ?? '';

    Widget imageWidget;

    try {
      imageWidget = image.isEmpty
          ? Container(
        color: RescueCard._lightGreen,
        child: Icon(
          Icons.pets,
          size: 36.r,
          color: RescueCard._primary,
        ),
      )
          : Image.memory(
        base64Decode(image),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: RescueCard._lightGreen,
          child: Icon(
            Icons.pets,
            size: 36.r,
            color: RescueCard._primary,
          ),
        ),
      );
    } catch (e) {
      imageWidget = Container(
        color: RescueCard._lightGreen,
        child: Icon(
          Icons.pets,
          size: 36.r,
          color: RescueCard._primary,
        ),
      );
    }

    return InkWell(onTap: () => Navigator.pushNamed(context, ApplicationRoutes.DetailsScreen,arguments: widget.rescueModel),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: RescueCard._border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 180.h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  imageWidget,

                  Positioned(
                    top: 8.h,
                    right: 8.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: RescueCard._primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.all(12.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1F3B38),
                    ),
                  ),

                  SizedBox(height: 4.h),

                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: RescueCard._grey,
                    ),
                  ),

                  SizedBox(height: 8.h),

                  Row(
                    children: [
                      _chip(
                        status,
                        RescueCard._lightGreen,
                        RescueCard._primary,
                      ),

                      SizedBox(width: 6.w),

                      _chip(
                        urgency,
                        RescueCard._lightPeach,
                        RescueCard._danger,
                      ),
                    ],
                  ),

                  SizedBox(height: 8.h),

                  Text(
                    'Reported by: $reporter',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: RescueCard._grey,
                    ),
                  ),

                  if (phone.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      phone,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: RescueCard._grey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text, Color bg, Color fg) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.w,
        vertical: 3.h,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}