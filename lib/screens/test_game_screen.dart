import 'package:flutter/material.dart';
import 'result_summary_screen.dart';

class TestGameScreen extends StatefulWidget {
  const TestGameScreen({super.key});

  @override
  State<TestGameScreen> createState() => _TestGameScreenState();
}

class _TestGameScreenState extends State<TestGameScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Audiometry Test')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Unity Audiometry Game Placeholder', style: TextStyle(fontSize: 20)),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const ResultSummaryScreen()),
                );
              },
              child: const Text('Finish Test'),
            ),
          ],
        ),
      ),
    );
  }
} 