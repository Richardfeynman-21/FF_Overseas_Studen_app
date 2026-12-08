import 'package:flutter/material.dart';
import 'dual_chat_screen.dart';

/// Legacy export wrapper mapping to [DualChatScreen].
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DualChatScreen(initialThread: 'ai');
  }
}
