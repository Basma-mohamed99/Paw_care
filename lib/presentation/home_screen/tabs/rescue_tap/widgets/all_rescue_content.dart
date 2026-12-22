import 'package:flutter/material.dart';
import 'package:paw_care/models/rescue_model.dart';
import 'package:paw_care/presentation/home_screen/tabs/rescue_tap/widgets/rescue_card.dart';

import '../../../../../source/remote/firestore_manger.dart';

class AllRescueContent extends StatefulWidget {
  const AllRescueContent({super.key});

  @override
  State<AllRescueContent> createState() => _AllRescueContentState();
}

class _AllRescueContentState extends State<AllRescueContent> {
  // بنحفظ الـ stream مرة واحدة عشان ما يتعملش من جديد مع كل rebuild
  late Stream<List<RescueModel>> _rescueStream;

  @override
  void initState() {
    super.initState();
    _rescueStream = FirestoreManger.streamAllRescued();
  }

  void _retry() {
    setState(() {
      _rescueStream = FirestoreManger.streamAllRescued();
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<RescueModel>>(
      stream: _rescueStream,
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

        final rescue = snapshot.data ?? [];

        if (rescue.isEmpty) {
          return const Center(
            child: Text("No Events Found"),
          );
        }

        return Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: rescue.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) => RescueCard(
              key: ValueKey(rescue[index].id),
              rescueModel: rescue[index],
            ),
          ),
        );
      },
    );
  }
}