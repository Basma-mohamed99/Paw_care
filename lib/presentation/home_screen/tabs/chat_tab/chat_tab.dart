
import 'package:flutter/material.dart';
import 'package:zego_zimkit/zego_zimkit.dart';

class ChatTab extends StatelessWidget {
  const ChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
      ),
      body: ZIMKitConversationListView(
        events: ZIMKitConversationListEvents(
          onPressed: (context, conversation, defaultAction) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ZIMKitMessageListPage(
                  conversationID: conversation.id,
                  conversationType: conversation.type,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
