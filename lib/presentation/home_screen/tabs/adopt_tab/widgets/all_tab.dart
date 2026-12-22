import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:paw_care/models/adopation_model.dart';
import 'package:paw_care/source/remote/firestore_manger.dart';

import 'adopt_card.dart';

class AllTab extends StatefulWidget {
  const AllTab({super.key});

  @override
  State<AllTab> createState() => _AllTabState();
}

class _AllTabState extends State<AllTab> {
  late Stream<List<AdopationModel>> _adoptionStream;

  @override
  void initState() {
    super.initState();
    _adoptionStream = FirestoreManger.streamAllAdoption();
  }

  void _retry() {
    setState(() {
      _adoptionStream = FirestoreManger.streamAllAdoption();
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