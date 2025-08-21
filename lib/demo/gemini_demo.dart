import 'package:flutter/material.dart';
import '../screens/lisa_chat_screen.dart';

class GeminiDemo extends StatelessWidget {
  const GeminiDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lisa - AI Hearing Assistant'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: const LisaChatScreen(),
    );
  }
}
