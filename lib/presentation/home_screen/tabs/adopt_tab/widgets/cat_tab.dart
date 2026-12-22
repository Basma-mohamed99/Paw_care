import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../models/adopation_model.dart';
import '../../../../../source/remote/firestore_manger.dart';
import 'adopt_card.dart';

class CatTab extends StatefulWidget {
  const CatTab({super.key});

  @override
  State<CatTab> createState() => _CatTabState();
}

class _CatTabState extends State<CatTab> {
  // بنحفظ الـ stream مرة واحدة عشان ما يتعملش من جديد مع كل rebuild
  late Stream<List<AdopationModel>> _adoptionStream;

  @override
  void initState() {
    super.initState();
    _adoptionStream = FirestoreManger.streamTypeAdoption("Cat");
  }

  void _retry() {
    setState(() {
      _adoptionStream = FirestoreManger.streamTypeAdoption("Cat");
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AdopationModel>>(
      stream: _adoptionStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Error"),
                Text("${snapshot.error}"),
                TextButton(
                  onPressed: _retry,
                  child: const Text("Try Again"),
                ),
              ],
            ),
          );
        }

        final adopation = snapshot.data ?? [];

        if (adopation.isEmpty) {
          return const Center(
            child: Text("No Events Found"),
          );
        }

        return GridView.builder(
          padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 18.h),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14.r,
            crossAxisSpacing: 14.r,
            childAspectRatio: 0.78,
          ),
          itemCount: adopation.length,
          itemBuilder: (context, i) => AdoptCard(
            key: ValueKey(adopation[i].id),
            adopationModel: adopation[i],
          ),
        );
      },
    );
  }
}