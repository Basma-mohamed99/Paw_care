import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../models/adopation_model.dart';
import '../../../../../source/remote/firestore_manger.dart';
import 'adopt_card.dart';

class CatTab extends StatelessWidget {
  const CatTab({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: FirestoreManger.getTypeAdopation("Cat"),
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
                  onPressed: () {},
                  child: const Text("Try Again"),
                ),
              ],
            ),
          );
        }

        List<AdopationModel> adopation = snapshot.data ?? [];

        if (adopation.isEmpty) {
          return const Center(
            child: Text("No Events Found"),
          );
        }

        print("Events are ready to display!");

        return GridView.builder(
          padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 18.h),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14.r,
            crossAxisSpacing: 14.r,
            childAspectRatio: 0.78,
          ),
          itemCount: adopation.length,
          itemBuilder: (context, i) =>  AdoptCard(adopationModel:adopation[i] ,),
        );
      },
    );
  }
}
