import 'package:flutter/material.dart';
import 'package:paw_care/models/rescue_model.dart';
import 'package:paw_care/presentation/home_screen/tabs/rescue_tap/widgets/rescue_card.dart';

import '../../../../../source/remote/firestore_manger.dart';

class AllRescueContent extends StatelessWidget {
  const AllRescueContent({super.key});

  @override
  Widget build(BuildContext context) {
    return  FutureBuilder(
      future: FirestoreManger.getAllRescued(),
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

        List<RescueModel> rescue = snapshot.data ?? [];
        if (rescue.isEmpty) {
          return const Center(
            child: Text("No Events Found"),
          );
        }
        print("Events are ready to display!");
        return   Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: rescue.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) =>  RescueCard(rescueModel: rescue[index],),
          ),
        );
      },
    )
    ;
  }
}

