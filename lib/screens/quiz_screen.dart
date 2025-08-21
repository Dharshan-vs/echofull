import 'package:flutter/material.dart';
import '../services/quiz_service.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';

class QuizScreen extends StatefulWidget {
  final String mode; // 'clinic' or 'game'
  const QuizScreen({super.key, required this.mode});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'Do you experience ringing, buzzing, or other noises in your ears (tinnitus)?',
      'options': ['Never', 'Occasionally', 'Frequently', 'Constantly']
    },
    {
      'question': 'Have you been exposed to loud sounds regularly (e.g., machinery, concerts, headphones at high volume, firearms)?',
      'options': ['Never', 'Rarely', 'Weekly', 'Daily']
    },
    {
      'question': 'Have you had any ear surgery, or a history of significant head/ear trauma?',
      'options': ['No', 'Yes']
    },
    {
      'question': 'Do you take medications known to affect hearing (e.g., certain antibiotics, chemotherapy drugs, or diuretics)?',
      'options': ['No', 'Yes']
    },
    {
      'question': 'Do you experience dizziness, imbalance, or a sense of fullness/pressure in the ears?',
      'options': ['Never', 'Occasionally', 'Frequently', 'Always']
    },
    {
      'question': 'Do you have a family history of hearing loss (parents, siblings, or close relatives)?',
      'options': ['No', 'Yes']
    },
    {
      'question': 'Do you notice hearing is worse in one ear compared to the other?',
      'options': ['No', 'Yes']
    },
    {
      'question': 'Have you ever had repeated ear infections or drainage from the ear?',
      'options': ['Within the past 6 months', 'Within the past 1 year', 'Over a year ago', 'Never']
    },
    {
      'question': 'Do you find yourself raising the volume of the television, radio, or phone to hear clearly?',
      'options': ['Never', 'Occasionally', 'Frequently', 'Always']
    },
    {
      'question': 'Do you feel you have difficulty hearing or understanding speech in certain situations (e.g., in noisy places, on the phone, during conversations)?',
      'options': ['Yes, Often', 'Yes, Sometimes', 'No, Never']
    },
    {
      'question': 'Do you feel that people often mumble or do you struggle to catch high-pitched sounds (like children’s voices or birds)?',
      'options': ['No', 'Yes']
    },
    {
      'question': 'When was the last time you had your ears professionally cleaned or checked for wax buildup?',
      'options': ['Within the past 6 months', 'Within the past 1 year', 'Over a year ago', 'Never']
    },
  ];
  int _current = 0;
  List<int?> _answers = List<int?>.filled(12, null);
  String _userAge = '';
  final TextEditingController _ageController = TextEditingController();
  bool _showSummary = false;
  bool _isLoading = false;
  Map<String, dynamic>? _latestResult;

  void _selectOption(int idx) {
    setState(() {
      _answers[_current] = idx;
    });
  }

  void _next() {
    if (_current < _questions.length - 1) {
      setState(() {
        _current++;
      });
    } else {
      // Move to age input after the last question
      setState(() {
        _current = _questions.length;
      });
    }
  }

  Future<void> _finishQuiz() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Calculate quiz result (supports variable option counts)
      final result = QuizService.calculateQuizResult(_answers, _questions);
      
      // Store result in Firebase (don't block UI)
      QuizService.storeQuizResult(
        mode: widget.mode,
        answers: _answers,
        percentage: result['percentage'],
        result: result['result'],
        questions: _questions,
        userAge: _userAge,
      );

      setState(() {
        _showSummary = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error finishing quiz: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLatestResult();
  }

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _loadLatestResult() async {
    try {
      final result = await QuizService.getLatestQuizResult();
      if (mounted) {
      setState(() {
        _latestResult = result;
      });
      }
    } catch (e) {
      print('Error loading latest result: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isGame = widget.mode == 'game';
    
    return Scaffold(
      backgroundColor: isDark ? TeslaTheme.background : LightTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '${widget.mode.toUpperCase()} Mode Quiz',
          style: (isDark ? TeslaTheme.textTheme.titleLarge : LightTheme.textTheme.titleLarge)?.copyWith(
            color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
          ),
        ),
      ),
      body: _isLoading
          ? Center(
              child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        color: isDark ? TeslaTheme.primary : LightTheme.primary,
                      ),
                  const SizedBox(height: 16),
                      Text(
                        'Processing your results...',
                        style: (isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge)?.copyWith(
                      color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                        ),
                      ),
                    ],
              ),
            )
          : _showSummary
              ? _buildSummaryScreen(isDark, isGame)
              : _buildQuizScreen(isDark),
    );
  }

  Widget _buildSummaryScreen(bool isDark, bool isGame) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle, 
            color: Colors.green,
            size: 80,
                      ),
          const SizedBox(height: 16),
                      Text(
                        'Quiz Complete!', 
            style: (isDark ? TeslaTheme.textTheme.headlineLarge : LightTheme.textTheme.headlineLarge)?.copyWith(
              color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: isDark ? TeslaTheme.cardGradient : LightTheme.cardGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: isDark ? TeslaTheme.cardShadow : LightTheme.cardShadow,
            ),
            child: Column(
              children: [
                Icon(
                  Icons.sentiment_very_satisfied,
                  color: Colors.green,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  'Quiz Completed!',
                  style: (isDark ? TeslaTheme.textTheme.headlineMedium : LightTheme.textTheme.headlineMedium)?.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Your results have been saved.', 
                  style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                    color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Container(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.speed),
              label: const Text('Environment'),
              style: OutlinedButton.styleFrom(
                foregroundColor: isDark ? TeslaTheme.primary : LightTheme.primary,
                side: BorderSide(color: isDark ? TeslaTheme.primary : LightTheme.primary, width: 1.5),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 12),
                    if (isGame)
            Container(
              width: double.infinity,
              child: ElevatedButton.icon(
                        onPressed: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const UnityLaunchScreen()),
                        ),
                        icon: const Icon(Icons.sports_esports),
                        label: const Text('Game Test'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? TeslaTheme.primary : LightTheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                        ),
                      ),
                  ],
      ),
    );
  }

  Widget _buildQuizScreen(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Show previous results if available
          if (_latestResult != null) 
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              child: _buildPreviousResultCard(isDark),
            ),
                      
                      Text(
                        'Quiz!!', 
                        style: (isDark ? TeslaTheme.textTheme.displaySmall : LightTheme.textTheme.displaySmall)?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
            ),
                      ),
                      const SizedBox(height: 18),
          
                      // Progress bar
          LinearProgressIndicator(
            value: (_current + 1) / (_questions.length + 1), // +1 for age question
                          backgroundColor: (isDark ? TeslaTheme.surface : LightTheme.surface).withValues(alpha: 0.3),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDark ? TeslaTheme.primary : LightTheme.primary
                          ),
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                        ),
          const SizedBox(height: 24),
          
          // Question container
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: isDark ? TeslaTheme.cardGradient : LightTheme.cardGradient,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: isDark ? TeslaTheme.cardShadow : LightTheme.cardShadow,
                        ),
                        child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                  // Check if this is the age step (after all questions)
                  if (_current == _questions.length) ...[
                    Text(
                      'What is your age?',
                      style: (isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall)?.copyWith(
                        color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      style: (isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge)?.copyWith(
                        color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter your age',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: isDark ? TeslaTheme.surface : LightTheme.surface,
                      ),
                      onChanged: (value) {
                        setState(() {
                          _userAge = value;
                        });
                      },
                    ),
                  ] else ...[
                            Text(
                              _questions[_current]['question'],
                      style: (isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall)?.copyWith(
                        color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
                      ),
                            ),
                            const SizedBox(height: 20),
                            ...List.generate((_questions[_current]['options'] as List).length, (idx) {
                              final selected = _answers[_current] == idx;
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Container(
                          width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => _selectOption(idx),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: selected 
                                      ? (isDark ? TeslaTheme.primary : LightTheme.primary)
                                      : (isDark ? TeslaTheme.surface : LightTheme.surface),
                                    foregroundColor: selected 
                                      ? Colors.white 
                                      : (isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                                    elevation: 0,
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      _questions[_current]['options'][idx],
                                      style: (isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge)?.copyWith(
                                        fontWeight: FontWeight.w500,
                                ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                ],
              ),
            ),
                        ),
                      ),
                      const SizedBox(height: 28),
          
          // Next/Finish button
          Container(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _current == _questions.length 
                ? (_userAge.isNotEmpty ? () async => await _finishQuiz() : null)
                : (_answers[_current] != null ? _next : null),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? TeslaTheme.primary : LightTheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          minimumSize: const Size(double.infinity, 56),
                        ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_current == _questions.length ? 'Finish' : 'Next'),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviousResultCard(bool isDark) {
    final result = _latestResult!;
    final mode = result['mode'] as String;
    final timestamp = result['timestamp'] as DateTime?;
    
    // Always show smile emoji and green color
    Color resultColor = Colors.green;
    IconData resultIcon = Icons.sentiment_very_satisfied;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isDark ? TeslaTheme.cardGradient : LightTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark ? TeslaTheme.cardShadow : LightTheme.cardShadow,
        border: Border.all(
          color: resultColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                resultIcon,
                color: resultColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last Quiz Result',
                      style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                        color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                      ),
                    ),
                    Text(
                      '${mode.toUpperCase()} Mode',
                      style: (isDark ? TeslaTheme.textTheme.bodySmall : LightTheme.textTheme.bodySmall)?.copyWith(
                        color: isDark ? TeslaTheme.textTertiary : LightTheme.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Quiz Completed',
                style: (isDark ? TeslaTheme.textTheme.headlineMedium : LightTheme.textTheme.headlineMedium)?.copyWith(
                  color: resultColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Quiz Completed',
            style: (isDark ? TeslaTheme.textTheme.titleMedium : LightTheme.textTheme.titleMedium)?.copyWith(
              color: resultColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (timestamp != null) ...[
            const SizedBox(height: 8),
            Text(
              'Taken on ${timestamp.day}/${timestamp.month}/${timestamp.year}',
              style: (isDark ? TeslaTheme.textTheme.bodySmall : LightTheme.textTheme.bodySmall)?.copyWith(
                color: isDark ? TeslaTheme.textTertiary : LightTheme.textTertiary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Placeholder class for Unity launch screen
class UnityLaunchScreen extends StatelessWidget {
  const UnityLaunchScreen({Key? key}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Game Test')),
      body: const Center(child: Text('Unity Game Test')),
    );
  }
} 