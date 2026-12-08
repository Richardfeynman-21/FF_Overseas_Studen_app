import 'package:flutter/material.dart';
import 'dual_chat_screen.dart';

class AiChatScreen extends StatelessWidget {
  const AiChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DualChatScreen(initialThread: 'ai');
  }
}
