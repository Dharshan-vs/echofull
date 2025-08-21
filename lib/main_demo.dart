import 'package:flutter/material.dart';
import 'demo/gemini_demo.dart';

void main() {
  runApp(const GeminiDemoApp());
}

class GeminiDemoApp extends StatelessWidget {
  const GeminiDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lisa - AI Hearing Assistant',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const GeminiDemo(),
    );
  }
}

