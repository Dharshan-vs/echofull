import 'package:flutter/material.dart';
import 'quiz_screen.dart';
import '../services/headphone_checker.dart';

class InstructionScreen extends StatelessWidget {
  const InstructionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Instructions')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Before you begin:',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            const Text('• Please wear headphones.', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            const Text('• Move to a quiet area.', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            const Text('• Follow on-screen instructions carefully.', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () async {
                final allowed = await HeadphoneChecker.ensureHeadphonesConnected(context);
                if (allowed) {
                  // ignore: use_build_context_synchronously
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const QuizScreen(mode: 'clinic')),
                  );
                }
              },
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
} 