import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';

class EchoGuideScreen extends StatefulWidget {
  const EchoGuideScreen({super.key});

  @override
  State<EchoGuideScreen> createState() => _EchoGuideScreenState();
}

class _EchoGuideScreenState extends State<EchoGuideScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  int _selectedCategory = 0;

  final List<String> _categories = [
    'Getting Started',
    'Test Types',
    'Tips & Tricks',
    'FAQ',
  ];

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
            // Header
            SliverToBoxAdapter(
              child: _buildHeader(isDark),
            ),
            
            // Category tabs
            SliverToBoxAdapter(
              child: _buildCategoryTabs(isDark),
            ),
            
            // Content
            SliverToBoxAdapter(
              child: _buildContent(isDark),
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

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDark ? TeslaTheme.surface : LightTheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? TeslaTheme.border : LightTheme.border),
            ),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(
                Icons.arrow_back,
                color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
                size: 24,
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          Text(
            'ECHO Guide',
            style: isDark ? TeslaTheme.textTheme.displaySmall : LightTheme.textTheme.displaySmall,
          ).animate(controller: _fadeController).fadeIn(),
          
          const SizedBox(height: 8),
          
          Text(
            'Learn how to use ECHO effectively for better hearing health',
            style: (isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge)?.copyWith(
              color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
            ),
          ).animate(controller: _fadeController).fadeIn(
            delay: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? TeslaTheme.surface : LightTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? TeslaTheme.border : LightTheme.border),
      ),
      child: Row(
        children: List.generate(
          _categories.length,
          (index) => Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedCategory = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedCategory == index 
                    ? (isDark ? TeslaTheme.primary : LightTheme.primary)
                    : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _categories[index],
                  textAlign: TextAlign.center,
                  style: (isDark ? TeslaTheme.textTheme.labelMedium : LightTheme.textTheme.labelMedium)?.copyWith(
                    color: _selectedCategory == index 
                      ? Colors.white 
                      : (isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary),
                    fontWeight: _selectedCategory == index 
                      ? FontWeight.w600 
                      : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ).animate(controller: _slideController).slideY(begin: 0.3, end: 0);
  }

  Widget _buildContent(bool isDark) {
    switch (_selectedCategory) {
      case 0:
        return _buildGettingStarted(isDark);
      case 1:
        return _buildTestTypes(isDark);
      case 2:
        return _buildTipsAndTricks(isDark);
      case 3:
        return _buildFAQ(isDark);
      default:
        return _buildGettingStarted(isDark);
    }
  }

  Widget _buildGettingStarted(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildGuideCard(
            isDark: isDark,
            icon: Icons.hearing,
            title: 'Prepare Your Environment',
            description: 'Find a quiet place and use headphones for accurate results.',
            steps: [
              'Choose a quiet room',
              'Use good quality headphones',
              'Set volume to comfortable level',
              'Take breaks if needed',
            ],
          ),
          
          const SizedBox(height: 20),
          
          _buildGuideCard(
            isDark: isDark,
            icon: Icons.smartphone,
            title: 'Device Setup',
            description: 'Ensure your device is properly configured for testing.',
            steps: [
              'Update app to latest version',
              'Grant microphone permissions',
              'Check audio output settings',
              'Test audio before starting',
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTestTypes(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildGuideCard(
            isDark: isDark,
            icon: Icons.flash_on,
            title: 'Quick Test',
            description: 'Fast 5-minute assessment for regular checkups.',
            steps: [
              'Basic hearing screening',
              'Quick results overview',
              'General recommendations',
              'Perfect for regular monitoring',
            ],
          ),
          
          const SizedBox(height: 20),
          
          _buildGuideCard(
            isDark: isDark,
            icon: Icons.sports_esports,
            title: 'Game Mode',
            description: 'Interactive gaming assessment for engaging testing.',
            steps: [
              'Fun game-based testing',
              'Engaging user experience',
              'Accurate results through play',
              'Ideal for children and adults',
            ],
          ),
          
          const SizedBox(height: 20),
          
          _buildGuideCard(
            isDark: isDark,
            icon: Icons.medical_services,
            title: 'Clinical Mode',
            description: 'Professional medical assessment with detailed reports.',
            steps: [
              'Clinical-grade accuracy',
              'Detailed medical reports',
              'Professional recommendations',
              'Suitable for medical use',
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTipsAndTricks(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildGuideCard(
            isDark: isDark,
            icon: Icons.lightbulb,
            title: 'Best Practices',
            description: 'Follow these tips for the most accurate results.',
            steps: [
              'Test at the same time daily',
              'Avoid testing when tired',
              'Use consistent equipment',
              'Keep testing environment stable',
            ],
          ),
          
          const SizedBox(height: 20),
          
          _buildGuideCard(
            isDark: isDark,
            icon: Icons.trending_up,
            title: 'Track Progress',
            description: 'Monitor your hearing health over time.',
            steps: [
              'Regular testing schedule',
              'Compare results over time',
              'Note any changes',
              'Share with healthcare provider',
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFAQ(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildFAQCard(
            isDark: isDark,
            question: 'How often should I test my hearing?',
            answer: 'We recommend testing every 3-6 months for regular monitoring, or as advised by your healthcare provider.',
          ),
          
          const SizedBox(height: 16),
          
          _buildFAQCard(
            isDark: isDark,
            question: 'Are the test results accurate?',
            answer: 'Yes, our tests use clinically validated methods and provide reliable results for screening purposes.',
          ),
          
          const SizedBox(height: 16),
          
          _buildFAQCard(
            isDark: isDark,
            question: 'Can I use this instead of a doctor visit?',
            answer: 'This is a screening tool and should not replace professional medical evaluation. Always consult a healthcare provider for medical concerns.',
          ),
          
          const SizedBox(height: 16),
          
          _buildFAQCard(
            isDark: isDark,
            question: 'What if I notice hearing changes?',
            answer: 'If you notice significant changes in your hearing, contact a healthcare provider immediately for professional evaluation.',
          ),
        ],
      ),
    );
  }

  Widget _buildGuideCard({
    required bool isDark,
    required IconData icon,
    required String title,
    required String description,
    required List<String> steps,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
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
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: TeslaTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: TeslaTheme.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                          color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...steps.asMap().entries.map((entry) {
              final index = entry.key;
              final step = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: isDark ? TeslaTheme.primary : LightTheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: (isDark ? TeslaTheme.textTheme.labelSmall : LightTheme.textTheme.labelSmall)?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        step,
                        style: isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQCard({
    required bool isDark,
    required String question,
    required String answer,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? TeslaTheme.surface : LightTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? TeslaTheme.border : LightTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: (isDark ? TeslaTheme.textTheme.titleMedium : LightTheme.textTheme.titleMedium)?.copyWith(
              fontWeight: FontWeight.w600,
              color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            answer,
            style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
              color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
