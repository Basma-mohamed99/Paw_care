import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:paw_care/core/application_routes.dart';
import 'package:paw_care/models/adopation_model.dart';

import 'adopation_details_screen.dart';

class AdoptCard extends StatefulWidget {
  final AdopationModel adopationModel;

  const AdoptCard({super.key, required this.adopationModel});

  static const _primary = Color(0xFF2A9D8F);
  static const _danger = Color(0xFFE76F51);
  static const _grey = Color(0xFF6B8280);
  static const _border = Color(0xFFD9ECE9);
  static const _lightGreen = Color(0xFFE0F4F1);
  static const _lightPeach = Color(0xFFFDE9E2);

  @override
  State<AdoptCard> createState() => _AdoptCardState();
}

class _AdoptCardState extends State<AdoptCard> {
  @override
  Widget build(BuildContext context) {
    String name = widget.adopationModel.name;
    String type = widget.adopationModel.animalType;
    String breed = widget.adopationModel.breed;
    String age = widget.adopationModel.age;
    String gender = widget.adopationModel.gender;
    String image = widget.adopationModel.imageUrl;

    Widget imageWidget;

    try {
      imageWidget = image.isEmpty
          ? Container(
              color: AdoptCard._lightGreen,
              child: Icon(Icons.pets, size: 36.r, color: AdoptCard._primary),
            )
          : Image.memory(
              base64Decode(image),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AdoptCard._lightGreen,
                child: Icon(Icons.pets, size: 36.r, color: AdoptCard._primary),
              ),
            );
    } catch (e) {
      imageWidget = Container(
        color: AdoptCard._lightGreen,
        child: Icon(Icons.pets, size: 36.r, color: AdoptCard._primary),
      );
    }

    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        ApplicationRoutes.AdopationDetailsScreen,
        arguments: widget.adopationModel
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: AdoptCard._border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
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
                        type,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: AdoptCard._primary,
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
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1F3B38),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    breed,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.sp, color: AdoptCard._grey),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      _chip(age, AdoptCard._lightGreen, AdoptCard._primary),
                      SizedBox(width: 6.w),
                      _chip(gender, AdoptCard._lightPeach, AdoptCard._danger),
                    ],
                  ),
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
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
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
