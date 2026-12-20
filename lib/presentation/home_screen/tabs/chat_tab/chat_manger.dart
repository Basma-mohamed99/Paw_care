import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zego_zimkit/zego_zimkit.dart';
import 'package:zego_zim/zego_zim.dart';
class ChatManager {

  // Connect Firebase user to ZEGOCLOUD
  static Future<void> connectUser({
    required String userName,
  }) async {

    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser == null) {
      throw Exception('User is not logged in');
    }

    await ZIMKit().connectUser(
      id: firebaseUser.uid,
      name: userName,
    );
  }


  static Future<void> openChat({
    required BuildContext context,
    required String receiverId,
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      throw Exception('User is not logged in');
    }

    final targetId = receiverId.trim();

    if (targetId.isEmpty) {
      throw Exception('Receiver ID is missing');
    }

    if (currentUser.uid == targetId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You cannot chat with yourself'),
        ),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ZIMKitMessageListPage(
          conversationID: targetId,
          conversationType: ZIMConversationType.peer,
        ),
      ),
    );
  }

}
