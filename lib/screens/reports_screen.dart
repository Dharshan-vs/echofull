import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/quiz_service.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';
import '../widgets/premium_animations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../themes/tokens.dart';
import '../widgets/skeleton.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  int _selectedTimeframe = 0;
  final List<String> _timeframes = ['Week', 'Month', 'Year'];
  List<Map<String, dynamic>> _results = [];
  bool _loadingResults = true;
  late final Stream<User?> _authStream;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _resultsSub;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _slideController.forward();
    });

    // Load results after auth is ready (fixes empty list on web refresh)
    _authStream = FirebaseAuth.instance.authStateChanges();
    _authSub = _authStream.listen((user) {
      if (user != null) {
        _startResultsStream(user.uid);
      } else {
        // Clear results when logged out to prevent leakage across accounts
        _resultsSub?.cancel();
        if (mounted) {
          setState(() {
            _results = [];
            _loadingResults = false;
          });
        }
      }
    });
    // If already logged in, start stream immediately
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      _startResultsStream(currentUser.uid);
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _authSub?.cancel();
    _resultsSub?.cancel();
    super.dispose();
  }

  Future<void> _loadResults() async {
    try {
      if (!mounted) return;
      setState(() { _loadingResults = true; });
      final r = await QuizService.getQuizResults();
      if (!mounted) return;
      setState(() {
        _results = r;
        _loadingResults = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingResults = false;
      });
    }
  }

  void _startResultsStream(String uid) {
    _resultsSub?.cancel();
    setState(() { _loadingResults = true; });
    _resultsSub = FirebaseFirestore.instance
        .collection('quiz_results')
        .doc(uid)
        .collection('results')
        .orderBy('clientTimestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      final next = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          ...data,
          'timestamp': data['timestamp']?.toDate() ??
              (data['clientTimestamp'] != null
                  ? DateTime.fromMillisecondsSinceEpoch(data['clientTimestamp'])
                  : null),
        };
      }).toList();
      if (!mounted) return;
      setState(() {
        _results = next;
        _loadingResults = false;
      });
    }, onError: (_) {
      if (!mounted) return;
      setState(() { _loadingResults = false; });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? TeslaTheme.background : LightTheme.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header with premium animation
            SliverToBoxAdapter(
              child: _buildHeader()
                  .animate()
                  .fade(duration: 600.ms)
                  .slideY(begin: 0.2, end: 0, duration: 800.ms),
            ),
            
            // Timeframe selector with animation
            SliverToBoxAdapter(
              child: _buildTimeframeSelector()
                  .animate()
                  .fade(duration: 600.ms, delay: 200.ms)
                  .slideY(begin: 0.3, end: 0, duration: 800.ms, delay: 200.ms),
            ),
            
            // Summary cards with staggered animation
            SliverToBoxAdapter(
              child: _buildSummaryCards()
                  .animate()
                  .fade(duration: 600.ms, delay: 400.ms)
                  .slideY(begin: 0.3, end: 0, duration: 800.ms, delay: 400.ms),
            ),
            
            // Hearing chart with premium animation
            SliverToBoxAdapter(
              child: _buildHearingChart()
                  .animate()
                  .fade(duration: 600.ms, delay: 600.ms)
                  .slideY(begin: 0.3, end: 0, duration: 800.ms, delay: 600.ms),
            ),
            
            // Recent tests with staggered animation
            SliverToBoxAdapter(
              child: _buildRecentTests()
                  .animate()
                  .fade(duration: 600.ms, delay: 800.ms)
                  .slideY(begin: 0.3, end: 0, duration: 800.ms, delay: 800.ms),
            ),
            
            // Bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = Theme.of(context).extension<AppTokens>();
    return Container(
          padding: EdgeInsets.all(t?.space24 ?? 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
          Text(
            'Reports',
            style: isDark ? TeslaTheme.textTheme.displaySmall : LightTheme.textTheme.displaySmall,
          ).animate(controller: _fadeController).fadeIn(duration: t?.durBase ?? const Duration(milliseconds: 200)),
          
                  SizedBox(height: t?.space8 ?? 8),
          
          Text(
            'Track your hearing health progress',
            style: (isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge)?.copyWith(
              color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
            ),
          ).animate(controller: _fadeController).fadeIn(delay: t?.durFast ?? const Duration(milliseconds: 120)),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: 'Refresh',
              onPressed: _loadResults,
              icon: Icon(
                Icons.refresh,
                color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
              ),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeframeSelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = Theme.of(context).extension<AppTokens>();
    return Container(
      margin: EdgeInsets.symmetric(horizontal: t?.space24 ?? 24),
      padding: EdgeInsets.all(t?.space4 ?? 4),
      decoration: BoxDecoration(
        color: isDark ? TeslaTheme.surface : LightTheme.surface,
        borderRadius: BorderRadius.circular(t?.radius12 ?? 12),
        border: Border.all(color: isDark ? TeslaTheme.border : LightTheme.border),
      ),
      child: Row(
        children: List.generate(
          _timeframes.length,
          (index) => Expanded(
            child: Material(
              color: _selectedTimeframe == index ? (isDark ? TeslaTheme.primary : LightTheme.primary) : Colors.transparent,
              borderRadius: BorderRadius.circular(t?.radius8 ?? 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(t?.radius8 ?? 8),
              onTap: () => setState(() => _selectedTimeframe = index),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: (t?.space12 ?? 12)),
                child: Text(
                  _timeframes[index],
                  textAlign: TextAlign.center,
                  style: (isDark ? TeslaTheme.textTheme.labelMedium : LightTheme.textTheme.labelMedium)?.copyWith(
                      color: _selectedTimeframe == index ? Colors.white : (isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary),
                      fontWeight: _selectedTimeframe == index ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ).animate(controller: _slideController).slideY(begin: 0.3, end: 0);
  }

  Widget _buildSummaryCards() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = Theme.of(context).extension<AppTokens>();
    return Container(
      padding: EdgeInsets.all(t?.space24 ?? 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Summary',
            style: (isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall)?.copyWith(
              color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
            ),
          ),
          SizedBox(height: t?.space16 ?? 16),
            Row(
              children: [
              Expanded(child: _buildSummaryCard(
                title: 'Average Score',
                value: '85%',
                trend: '+5%',
                isPositive: true,
                icon: Icons.trending_up,
                color: TeslaTheme.success,
              )),
              SizedBox(width: t?.space12 ?? 12),
              Expanded(child: _buildSummaryCard(
                title: 'Tests Taken',
                value: '12',
                trend: '+2',
                isPositive: true,
                icon: Icons.assessment,
                color: TeslaTheme.primary,
              )),
            ],
          ),
            SizedBox(height: t?.space12 ?? 12),
          Row(
            children: [
              Expanded(child: _buildSummaryCard(
                title: 'Left Ear',
                value: '82%',
                trend: '+3%',
                isPositive: true,
                icon: Icons.hearing,
                color: TeslaTheme.secondary,
              )),
              SizedBox(width: t?.space12 ?? 12),
              Expanded(child: _buildSummaryCard(
                title: 'Right Ear',
                value: '88%',
                trend: '+7%',
                isPositive: true,
                icon: Icons.hearing,
                color: TeslaTheme.accent,
              )),
            ],
          ),
        ],
      ),
    ).animate(controller: _slideController).slideY(begin: 0.3, end: 0, delay: const Duration(milliseconds: 100));
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required String trend,
    required bool isPositive,
    required IconData icon,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isDark ? TeslaTheme.cardGradient : LightTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark ? TeslaTheme.cardShadow : LightTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (isPositive ? Colors.green : Colors.red).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPositive ? Icons.trending_up : Icons.trending_down,
                      color: isPositive ? Colors.green : Colors.red,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      trend,
                      style: (isDark ? TeslaTheme.textTheme.labelSmall : LightTheme.textTheme.labelSmall)?.copyWith(
                        color: isPositive ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: (isDark ? TeslaTheme.textTheme.headlineMedium : LightTheme.textTheme.headlineMedium)?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
              color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHearingChart() {
    return Container(
      margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
        gradient: TeslaTheme.cardGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: TeslaTheme.cardShadow,
          ),
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hearing Progress',
                style: TeslaTheme.textTheme.headlineSmall,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: TeslaTheme.success.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Improving',
                  style: TeslaTheme.textTheme.labelSmall?.copyWith(
                    color: TeslaTheme.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
              const SizedBox(height: 24),
              SizedBox(
            height: 200,
                child: LineChart(
                  LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 20,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: TeslaTheme.border,
                      strokeWidth: 1,
                    );
                  },
                ),
                    titlesData: FlTitlesData(
                  show: true,
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                          getTitlesWidget: (value, meta) {
                        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                        if (value.toInt() >= 0 && value.toInt() < days.length) {
                          return Text(
                            days[value.toInt()],
                            style: TeslaTheme.textTheme.bodySmall?.copyWith(
                              color: TeslaTheme.textTertiary,
                            ),
                          );
                        }
                        return const Text('');
                          },
                        ),
                      ),
                  leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                      interval: 20,
                          getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: TeslaTheme.textTheme.bodySmall?.copyWith(
                            color: TeslaTheme.textTertiary,
                          ),
                        );
                      },
                      reservedSize: 40,
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: 100,
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 75),
                      FlSpot(1, 78),
                      FlSpot(2, 82),
                      FlSpot(3, 79),
                      FlSpot(4, 85),
                      FlSpot(5, 88),
                      FlSpot(6, 90),
                    ],
                    isCurved: true,
                    color: TeslaTheme.primary,
                    barWidth: 3,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: TeslaTheme.primary,
                          strokeWidth: 2,
                          strokeColor: TeslaTheme.background,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: TeslaTheme.primary.withOpacity(0.1),
                ),
              ),
            ],
          ),
        ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTests() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Tests',
            style: (isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall)?.copyWith(
              color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          if (_loadingResults)
            const Center(child: CircularProgressIndicator())
          else if (_results.isEmpty)
            Text(
              'No tests yet. Take a quiz to see results here.',
              style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)
                  ?.copyWith(color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary),
            )
          else
            ..._results.take(5).map((r) {
              final dt = r['timestamp'] as DateTime?;
              final date = dt != null ? '${dt.day}/${dt.month}/${dt.year}' : '—';
              final time = dt != null ? '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}' : '';
              final type = (r['mode'] ?? 'Quiz').toString();
              final color = isDark ? TeslaTheme.primary : LightTheme.primary;
              final double? pct = (r['percentage'] as num?)?.toDouble();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () => _showQuizDetails(r),
                  child: _buildTestCard(
                    date: date,
                    time: time,
                    score: pct != null ? '${pct.round()}%' : 'View Details',
                    type: type,
            status: 'Completed',
                    color: color,
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  void _showQuizDetails(Map<String, dynamic> quizResult) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final answers = List<int?>.from(quizResult['answers'] ?? []);
    
    // Debug: Print the quiz result to see what's stored
    // Debug logs removed in production
    
    final questions = List<Map<String, dynamic>>.from(quizResult['questions'] ?? []);
    final result = quizResult['result'] as String? ?? 'Unknown';
    final double percentage = (quizResult['percentage'] as num?)?.toDouble() ?? 0.0;
    
    
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: isDark ? TeslaTheme.surface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.quiz,
                    color: isDark ? TeslaTheme.primary : LightTheme.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${quizResult['mode'] ?? 'Quiz'} Results',
                      style: (isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall)?.copyWith(
                        color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close,
                      color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? TeslaTheme.background : Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quiz Result',
                            style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                              color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                            ),
                          ),
                          Text(
                            '${quizResult['mode'] ?? 'Quiz'} Mode',
                            style: (isDark ? TeslaTheme.textTheme.headlineMedium : LightTheme.textTheme.headlineMedium)?.copyWith(
                              color: isDark ? TeslaTheme.primary : LightTheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: (isDark ? TeslaTheme.primary : LightTheme.primary).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Score: ${percentage.toStringAsFixed(0)}%',
                                  style: (isDark ? TeslaTheme.textTheme.labelMedium : LightTheme.textTheme.labelMedium)?.copyWith(
                                    color: isDark ? TeslaTheme.primary : LightTheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _getResultColor(result).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Result: $result',
                                  style: (isDark ? TeslaTheme.textTheme.labelMedium : LightTheme.textTheme.labelMedium)?.copyWith(
                                    color: _getResultColor(result),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _exportToPDF(quizResult),
                        icon: const Icon(Icons.picture_as_pdf, size: 16),
                        label: const Text('Export PDF'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? TeslaTheme.primary : LightTheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Your Answers',
                style: (isDark ? TeslaTheme.textTheme.titleMedium : LightTheme.textTheme.titleMedium)?.copyWith(
                  color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
              Flexible(
                child: questions.isEmpty 
                  ? Container(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'No questions found in this quiz result.',
                          style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                            color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: questions.length,
                      itemBuilder: (context, index) {
                        final question = questions[index];
                        final answer = answers.length > index ? answers[index] : null;
                        
                        // Safely get the question text and options
                        final questionText = question['question']?.toString() ?? 'Question ${index + 1}';
                        final options = List<String>.from(question['options'] ?? []);
                        
                        String selectedOption;
                        if (answer == null) {
                          selectedOption = 'Not answered';
                        } else if (answer >= 0 && answer < options.length) {
                          selectedOption = options[answer];
                        } else {
                          selectedOption = 'Invalid answer';
                        }
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? TeslaTheme.background : Colors.grey[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDark ? TeslaTheme.border : LightTheme.border,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Q${index + 1}: $questionText',
                                style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                                  color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Selected: $selectedOption',
                                style: (isDark ? TeslaTheme.textTheme.bodySmall : LightTheme.textTheme.bodySmall)?.copyWith(
                                  color: isDark ? TeslaTheme.primary : LightTheme.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getResultColor(String result) {
    switch (result) {
      case 'Excellent':
        return Colors.green;
      case 'Good':
        return Colors.blue;
      case 'Fair':
        return Colors.orange;
      case 'Poor':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }



  Widget _buildTestCard({
    required String date,
    required String time,
    required String score,
    required String type,
    required String status,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tokens = Theme.of(context).extension<AppTokens>();
    
    return Container(
      margin: EdgeInsets.only(bottom: tokens?.space16 ?? 16),
      decoration: BoxDecoration(
        gradient: isDark 
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  TeslaTheme.card,
                  TeslaTheme.card.withValues(alpha: 0.8),
                ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  Colors.grey.shade50,
                ],
              ),
        borderRadius: BorderRadius.circular(tokens?.radius24 ?? 24),
        border: Border.all(
          color: isDark 
              ? TeslaTheme.border.withValues(alpha: 0.3)
              : Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                  spreadRadius: 0,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                  spreadRadius: 0,
                ),
              ],
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens?.space24 ?? 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon and type
            Row(
        children: [
          Container(
                  width: 56,
                  height: 56,
            decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color.withValues(alpha: 0.2),
                        color.withValues(alpha: 0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(tokens?.radius16 ?? 16),
                    border: Border.all(
                      color: color.withValues(alpha: 0.3),
                      width: 1,
                    ),
            ),
            child: Icon(
              Icons.hearing,
              color: color,
                    size: 28,
            ),
          ),
                SizedBox(width: tokens?.space16 ?? 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type,
                        style: (isDark ? TeslaTheme.textTheme.titleLarge : LightTheme.textTheme.titleLarge)?.copyWith(
                    color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                  ),
                ),
                      SizedBox(height: tokens?.space4 ?? 4),
                Text(
                  '$date at $time',
                  style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                    color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
                // Score badge
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens?.space12 ?? 12,
                    vertical: tokens?.space8 ?? 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color,
                        color.withValues(alpha: 0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(tokens?.radius12 ?? 12),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                score,
                    style: (isDark ? TeslaTheme.textTheme.titleLarge : LightTheme.textTheme.titleLarge)?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            
            SizedBox(height: tokens?.space16 ?? 16),
            
            // Status indicator
            Row(
              children: [
              Container(
                  width: 8,
                  height: 8,
                decoration: BoxDecoration(
                    color: _getStatusColor(status),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _getStatusColor(status).withValues(alpha: 0.4),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: tokens?.space8 ?? 8),
                Text(
                  status,
                  style: (isDark ? TeslaTheme.textTheme.labelLarge : LightTheme.textTheme.labelLarge)?.copyWith(
                    color: _getStatusColor(status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                // Action buttons
                Row(
                  children: [
                    _buildActionButton(
                      icon: Icons.visibility,
                      label: 'View',
                      onTap: () => _showQuizDetails(_results.firstWhere((r) => 
                        '${r['timestamp']?.day}/${r['timestamp']?.month}/${r['timestamp']?.year}' == date &&
                        '${r['timestamp']?.hour.toString().padLeft(2, '0')}:${r['timestamp']?.minute.toString().padLeft(2, '0')}' == time
                      )),
                    ),
                    SizedBox(width: tokens?.space8 ?? 8),
                    _buildActionButton(
                      icon: Icons.download,
                      label: 'Export',
                      onTap: () => _exportToPDF(_results.firstWhere((r) => 
                        '${r['timestamp']?.day}/${r['timestamp']?.month}/${r['timestamp']?.year}' == date &&
                        '${r['timestamp']?.hour.toString().padLeft(2, '0')}:${r['timestamp']?.minute.toString().padLeft(2, '0')}' == time
                      )),
              ),
            ],
          ),
        ],
            ),
          ],
        ),
      ),
    ).animate()
      .fade(duration: 600.ms)
      .slideY(begin: 0.2, end: 0, duration: 800.ms, curve: Curves.easeOutCubic);
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'excellent':
        return Colors.green;
      case 'good':
        return Colors.blue;
      case 'fair':
        return Colors.orange;
      case 'poor':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tokens = Theme.of(context).extension<AppTokens>();
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: tokens?.space12 ?? 12,
          vertical: tokens?.space8 ?? 8,
        ),
        decoration: BoxDecoration(
          color: isDark 
              ? TeslaTheme.surface.withValues(alpha: 0.5)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(tokens?.radius8 ?? 8),
          border: Border.all(
            color: isDark 
                ? TeslaTheme.border.withValues(alpha: 0.2)
                : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
            ),
            SizedBox(width: tokens?.space4 ?? 4),
            Text(
              label,
              style: (isDark ? TeslaTheme.textTheme.labelSmall : LightTheme.textTheme.labelSmall)?.copyWith(
                color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportToPDF(Map<String, dynamic> quizResult) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Prefer the stored name in the quiz result; fallback to FirebaseAuth.displayName, then email
      String userName = 'User';
      if (quizResult['userName'] != null && quizResult['userName'].toString().isNotEmpty) {
        userName = quizResult['userName'].toString();
      } else if (user.displayName != null && user.displayName!.isNotEmpty) {
        userName = user.displayName!;
      } else if (user.email != null) {
        userName = user.email!;
      }
      
      final userAge = quizResult['userAge'] ?? 'Not provided';
      final quizMode = quizResult['mode'] ?? 'Quiz';
      final double percentage = (quizResult['percentage'] as num?)?.toDouble() ?? 0.0;
      final String resultLabel = (quizResult['result']?.toString() ?? '').isNotEmpty ? quizResult['result'].toString() : '—';
      final timestamp = quizResult['timestamp'] as DateTime? ?? DateTime.now();
      final answers = List<int?>.from(quizResult['answers'] ?? []);
      final questions = List<Map<String, dynamic>>.from(quizResult['questions'] ?? []);
      
      // Debug logging
      

      // Create PDF
      
      final pdf = pw.Document();

      
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (pw.Context context) {
            final headerBlue = PdfColor.fromInt(0xFF3B82F6);
            final lightBlue = PdfColor.fromInt(0xFFE0F2FE);
            final textDark = PdfColors.black;

            pw.Widget header() => pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: headerBlue,
                borderRadius: pw.BorderRadius.circular(12),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('ECHO Hearing Assessment Report', style: pw.TextStyle(color: PdfColors.white, fontSize: 20, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 4),
                      pw.Text('Generated: ${timestamp.day}/${timestamp.month}/${timestamp.year}  ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}', style: pw.TextStyle(color: PdfColors.white, fontSize: 10)),
                    ],
                  ),
                  pw.Text('CONFIDENTIAL', style: pw.TextStyle(color: PdfColors.white, fontSize: 10, fontWeight: pw.FontWeight.bold)),
                ],
              ),
            );

            pw.Widget infoCard(String label, String value) => pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: lightBlue,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(label, style: pw.TextStyle(fontSize: 10, color: textDark)),
                  pw.SizedBox(height: 4),
                  pw.Text(value, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: textDark)),
                ],
              ),
            );

            final rows = <pw.TableRow>[
              pw.TableRow(
                decoration: pw.BoxDecoration(color: lightBlue),
                children: [
                  pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Question', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                  pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Answer', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                ],
              )
            ];

            for (int i = 0; i < questions.length; i++) {
              final question = questions[i];
              final questionText = question['question']?.toString() ?? 'Question ${i + 1}';
              final options = List<String>.from(question['options'] ?? []);
              final a = i < answers.length ? answers[i] : null;
              String selected = 'Not answered';
              if (a != null && a >= 0 && a < options.length) selected = options[a];
              rows.add(
                pw.TableRow(
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Q${i + 1}: $questionText', style: const pw.TextStyle(fontSize: 10))),
                    pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(selected, style: const pw.TextStyle(fontSize: 10))),
                  ],
                ),
              );
            }

            return [
              header(),
              pw.SizedBox(height: 16),
              pw.Row(
                children: [
                  pw.Expanded(child: infoCard('Full Name', userName)),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: infoCard('Age', '$userAge')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: infoCard('Test Mode', quizMode.toString().toUpperCase())),
                ],
              ),
              pw.SizedBox(height: 8),
              pw.Row(
                children: [
                  pw.Expanded(child: infoCard('Score', '${percentage.toStringAsFixed(0)}%')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: infoCard('Result', resultLabel)),
                  pw.SizedBox(width: 8),
                  pw.SizedBox(width: 0),
                ],
              ),
              pw.SizedBox(height: 16),
              pw.Text('Assessment Questions & Responses', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: textDark)),
              pw.SizedBox(height: 8),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColor.fromInt(0xFFE2E8F0), width: 1),
                columnWidths: {
                  0: const pw.FlexColumnWidth(3),
                  1: const pw.FlexColumnWidth(2),
                },
                children: rows,
              ),
            ];
          },
        ),
      );

      // Save/share PDF in a web-friendly way
      final bytes = await pdf.save();
      await Printing.sharePdf(bytes: bytes, filename: 'echo_quiz_report.pdf');
      

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF exported successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error exporting PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
} 