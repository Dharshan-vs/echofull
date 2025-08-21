import 'package:flutter/material.dart';
import '../services/headphone_checker.dart';

class PreparationScreen extends StatefulWidget {
  const PreparationScreen({super.key});

  @override
  State<PreparationScreen> createState() => _PreparationScreenState();
}

class _PreparationScreenState extends State<PreparationScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preparation')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Please wear headphones/earphones.', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            const Text('Ensure the environment is quieter than 40 dB (simulated).', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () async {
                final allowed = await HeadphoneChecker.ensureHeadphonesConnected(context);
                if (allowed) {
                  // ignore: use_build_context_synchronously
                  Navigator.pushReplacementNamed(context, '/quiz');
                }
              },
              child: const Text('I am ready'),
            ),
          ],
        ),
      ),
    );
  }
} 