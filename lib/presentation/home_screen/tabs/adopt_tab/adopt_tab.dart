import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:paw_care/core/application_routes.dart';
import 'package:paw_care/presentation/home_screen/tabs/adopt_tab/widgets/all_tab.dart';
import 'package:paw_care/presentation/home_screen/tabs/adopt_tab/widgets/cat_tab.dart';
import 'package:paw_care/presentation/home_screen/tabs/adopt_tab/widgets/dog_tab.dart';



class AdoptTab extends StatefulWidget {
  const AdoptTab({super.key});

  @override
  State<AdoptTab> createState() => _AdoptTabState();
}

class _AdoptTabState extends State<AdoptTab>
    with SingleTickerProviderStateMixin {
  static const _primary = Color(0xFF2A9D8F);
  static const _grey = Color(0xFF6B8280);
  static const _border = Color(0xFFD9ECE9);

  final List<String> filters = ['All Pets', 'Dogs', 'Cats'];

  late final TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(length: filters.length, vsync: this);
    // علشان شكل الـ pill يتغير مع الضغط والسحب
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F9F8),
      body: Column(
        children: [
          _header(context),
          SizedBox(height: 16.h),
          _listPetCard(),
          SizedBox(height: 14.h),
          Expanded(
            child: TabBarView(
              controller: _controller,
              children: const [
                AllTab(),
                DogTab(),
                CatTab(),
              ],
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
        18.h,
      ),
      decoration: const BoxDecoration(
        color: _primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Adopt a Pet',
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Find your perfect companion',
            style: TextStyle(fontSize: 12.sp, color: Colors.white70),
          ),
          SizedBox(height: 14.h),

          // البحث
          SizedBox(height: 14.h),

          // التاب بار (All / Dogs / Cats)
          TabBar(
            controller: _controller,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            padding: EdgeInsets.zero,
            indicator: const BoxDecoration(),
            dividerHeight: 0,
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            labelPadding: EdgeInsets.only(right: 8.w),
            tabs: [
              for (int i = 0; i < filters.length; i++)
                Tab(
                  height: 36.h,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 18.w),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _controller.index == i
                          ? Colors.white
                          : Colors.white24,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      filters[i],
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color:
                        _controller.index == i ? _primary : Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // كارت "List a Pet for Adoption"
  Widget _listPetCard() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, ApplicationRoutes.addPetAdoptation);
        }, // TODO: افتح شاشة إضافة حيوان للتبني
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: _border),
          ),
          child: Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: _primary,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(Icons.add, size: 24.r, color: Colors.white),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'List a Pet for Adoption',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1F3B38),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Help a pet find a safe, loving home',
                      style: TextStyle(fontSize: 11.sp, color: _grey),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 22.r, color: _primary),
            ],
          ),
        ),
      ),
    );
  }
}
