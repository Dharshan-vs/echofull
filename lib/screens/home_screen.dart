import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';
import '../providers/theme_provider.dart';
import '../widgets/premium_animations.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/quiz_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  Map<String, dynamic>? _latestQuizResult;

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
    
    _loadLatestQuizResult();
  }

  Future<void> _loadLatestQuizResult() async {
    try {
      final result = await QuizService.getLatestQuizResult();
      if (!mounted) return;
      setState(() {
        _latestQuizResult = result;
      });
    } catch (e) {
      print('Error loading latest quiz result: $e');
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? TeslaTheme.background : LightTheme.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header section with premium animation
            SliverToBoxAdapter(
              child: _buildHeader(isDark)
                  .animate()
                  .fade(duration: 600.ms)
                  .slideY(begin: 0.2, end: 0, duration: 800.ms),
            ),
            
            // Quick actions section with staggered animation
            SliverToBoxAdapter(
              child: _buildQuickActions(isDark)
                  .animate()
                  .fade(duration: 600.ms, delay: 200.ms)
                  .slideY(begin: 0.3, end: 0, duration: 800.ms, delay: 200.ms),
            ),
            
            // Health status section with premium animation
            SliverToBoxAdapter(
              child: _buildHealthStatus(isDark)
                  .animate()
                  .fade(duration: 600.ms, delay: 400.ms)
                  .slideY(begin: 0.3, end: 0, duration: 800.ms, delay: 400.ms),
            ),
            
            // Recent activity removed per request
            
            // Bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
          children: [
              // Profile avatar
            Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: TeslaTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: TeslaTheme.cardShadow,
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              
                  const SizedBox(width: 16),
              
              // Welcome text
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Text(
                      'Welcome!!!',
                      style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                        color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Dharshan',
                      style: isDark ? TeslaTheme.textTheme.headlineMedium : LightTheme.textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
              
              // Notification bell and theme toggle
              Row(
                children: [
                  // Theme toggle button
                  Consumer<ThemeProvider>(
                    builder: (context, themeProvider, child) {
                      return GestureDetector(
                        onTap: () => themeProvider.toggleTheme(),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: isDark ? TeslaTheme.surface : LightTheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isDark ? TeslaTheme.border : LightTheme.border),
                          ),
                          child: Icon(
                            themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                            color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                            size: 24,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  // Notification bell
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isDark ? TeslaTheme.surface : LightTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isDark ? TeslaTheme.border : LightTheme.border),
                    ),
                    child: Icon(
                      Icons.notifications_outlined,
                      color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                      size: 24,
                    ),
                  ),
                    ],
                  ),
                ],
              ),
          
          const SizedBox(height: 24),
          
          // Search bar
          Container(
            decoration: BoxDecoration(
              color: isDark ? TeslaTheme.surface : LightTheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? TeslaTheme.border : LightTheme.border,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark 
                    ? Colors.black.withValues(alpha: 0.1) 
                    : Colors.blue.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              style: (isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge)?.copyWith(
                color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Search doctors, tests, or services...',
                hintStyle: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                  color: isDark ? TeslaTheme.textTertiary : LightTheme.textTertiary,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                  size: 22,
                ),
                suffixIcon: Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.mic,
                    color: isDark ? TeslaTheme.primary : LightTheme.primary,
                    size: 20,
                  ),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
              ),
            ),
                    ),
                  ],
                ),
    ).animate(controller: _fadeController).fadeIn();
  }

  Widget _buildQuickActions(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildActionCard(
                icon: Icons.hearing,
                title: 'Echo Scan',
                subtitle: 'Hearing Test',
                gradient: isDark ? TeslaTheme.primaryGradient : LightTheme.primaryGradient,
                onTap: () => Navigator.pushNamed(context, '/mode_select'),
                isDark: isDark,
              )),
              const SizedBox(width: 12),
              Expanded(child: _buildActionCard(
                icon: Icons.chat_bubble_outline,
                title: 'Ask LISA',
                subtitle: 'AI Assistant',
                gradient: isDark ? TeslaTheme.secondaryGradient : LightTheme.secondaryGradient,
                onTap: () => Navigator.pushNamed(context, '/lisa'),
                isDark: isDark,
              )),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildActionCard(
                icon: Icons.play_circle_outline,
                title: 'ECHO Guide',
                subtitle: 'Tutorial',
                gradient: const LinearGradient(
                  colors: [TeslaTheme.accent, Color(0xFFFF8A65)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () => Navigator.pushNamed(context, '/echo_guide'),
                isDark: isDark,
              )),
              const SizedBox(width: 12),
              Expanded(child: _buildActionCard(
                icon: Icons.medical_services_outlined,
                title: 'Find Doctor',
                subtitle: 'Specialists',
                gradient: const LinearGradient(
                  colors: [Color(0xFF9C27B0), Color(0xFFE1BEE7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () => Navigator.pushNamed(context, '/doctors'),
                isDark: isDark,
              )),
            ],
          ),
        ],
      ),
    ).animate(controller: _slideController).slideY(begin: 0.3, end: 0);
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required LinearGradient gradient,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isDark ? TeslaTheme.cardShadow : LightTheme.cardShadow,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
              Icon(
                icon,
                color: Colors.white,
                size: 24,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: (isDark ? TeslaTheme.textTheme.titleMedium : LightTheme.textTheme.titleMedium)?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: (isDark ? TeslaTheme.textTheme.bodySmall : LightTheme.textTheme.bodySmall)?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
                ],
              ),
            ),
      ),
    );
  }

  Widget _buildHealthStatus(bool isDark) {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: isDark ? TeslaTheme.cardGradient : LightTheme.cardGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDark ? TeslaTheme.cardShadow : LightTheme.cardShadow,
      ),
              child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                        Text(
            'Hearing Health',
            style: isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall,
          ),
              if (_latestQuizResult != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getResultColor(_latestQuizResult!['result']).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_latestQuizResult!['percentage'].toStringAsFixed(1)}%',
                    style: TeslaTheme.textTheme.labelSmall?.copyWith(
                      color: _getResultColor(_latestQuizResult!['result']),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: TeslaTheme.textSecondary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'No Data',
                    style: TeslaTheme.textTheme.labelSmall?.copyWith(
                      color: TeslaTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 20),
                      FlSpot(1, 35),
                      FlSpot(2, 25),
                      FlSpot(3, 40),
                      FlSpot(4, 30),
                      FlSpot(5, 45),
                    ],
                    isCurved: true,
                    color: isDark ? TeslaTheme.primary : LightTheme.primary,
                    barWidth: 3,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: isDark ? TeslaTheme.primary : LightTheme.primary,
                          strokeWidth: 2,
                          strokeColor: isDark ? TeslaTheme.background : LightTheme.background,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: (isDark ? TeslaTheme.primary : LightTheme.primary).withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildHealthMetric('Left Ear', '85%', isDark ? TeslaTheme.primary : LightTheme.primary, isDark),
              _buildHealthMetric('Right Ear', '92%', isDark ? TeslaTheme.secondary : LightTheme.secondary, isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHealthMetric(String label, String value, Color color, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Text(
          label,
          style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
            color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: (isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall)?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // Recent activity section removed per request

  Color _getResultColor(String result) {
    switch (result) {
      case 'Excellent':
        return Colors.green;
      case 'Good':
        return Colors.blue;
      case 'Fair':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }
} 