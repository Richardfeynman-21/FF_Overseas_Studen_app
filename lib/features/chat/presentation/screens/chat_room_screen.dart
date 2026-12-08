import 'package:flutter/material.dart';
import 'dual_chat_screen.dart';

class ChatRoomScreen extends StatelessWidget {
  final String roomId;

  const ChatRoomScreen({
    super.key,
    required this.roomId,
  });

  @override
  Widget build(BuildContext context) {
    return const DualChatScreen(initialThread: 'counselor');
  }
}
