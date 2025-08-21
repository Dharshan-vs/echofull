import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _fadeController;
  late AnimationController _slideController;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: 'Welcome to ECHO',
      subtitle: 'Your personal hearing health companion powered by AI',
      description: 'Get accurate hearing assessments, personalized recommendations, and expert guidance all in one place.',
      icon: Icons.hearing,
      gradient: TeslaTheme.primaryGradient,
    ),
    OnboardingPage(
      title: 'AI-Powered Testing',
      subtitle: 'Advanced hearing assessment technology',
      description: 'Our AI-driven tests provide professional-grade accuracy in the comfort of your home.',
      icon: Icons.psychology,
      gradient: TeslaTheme.secondaryGradient,
    ),
    OnboardingPage(
      title: 'Meet LISA',
      subtitle: 'Your AI health assistant',
      description: 'Get instant answers, personalized advice, and expert recommendations from our AI assistant.',
      icon: Icons.chat_bubble_outline,
      gradient: const LinearGradient(
        colors: [TeslaTheme.accent, Color(0xFFFF8A65)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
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
    _pageController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void _skipToLogin() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? TeslaTheme.background : LightTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: TextButton(
                  onPressed: _skipToLogin,
                  child: Text(
                    'Skip',
                    style: TeslaTheme.textTheme.labelLarge?.copyWith(
                      color: TeslaTheme.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
            
            // Page content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _buildPage(_pages[index]);
                },
              ),
            ),
            
            // Bottom section
            _buildBottomSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingPage page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon section
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              gradient: page.gradient,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: page.gradient.colors.first.withValues(alpha: 0.3),
                  blurRadius: 40,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              page.icon,
              size: 80,
              color: Colors.white,
            ),
          ).animate(controller: _fadeController).scale(
            begin: const Offset(0.8, 0.8),
            end: const Offset(1.0, 1.0),
            curve: Curves.elasticOut,
          ),
          
          const SizedBox(height: 48),
          
          // Title
          Text(
            page.title,
            style: TeslaTheme.textTheme.displaySmall,
            textAlign: TextAlign.center,
          ).animate(controller: _slideController).slideY(
            begin: 0.3,
            end: 0,
            curve: Curves.easeOutCubic,
          ),
          
          const SizedBox(height: 16),
          
          // Subtitle
          Text(
            page.subtitle,
            style: TeslaTheme.textTheme.headlineMedium?.copyWith(
              color: TeslaTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ).animate(controller: _slideController).slideY(
            begin: 0.3,
            end: 0,
            curve: Curves.easeOutCubic,
            delay: const Duration(milliseconds: 100),
          ),
          
          const SizedBox(height: 24),
          
          // Description
          Text(
            page.description,
            style: TeslaTheme.textTheme.bodyLarge?.copyWith(
              color: TeslaTheme.textTertiary,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ).animate(controller: _slideController).slideY(
            begin: 0.3,
            end: 0,
            curve: Curves.easeOutCubic,
            delay: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          // Page indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _pages.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentPage == index ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentPage == index 
                    ? TeslaTheme.primary 
                    : TeslaTheme.textTertiary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Next/Get Started button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _nextPage,
              style: ElevatedButton.styleFrom(
                backgroundColor: TeslaTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                style: TeslaTheme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Sign in link
          if (_currentPage == _pages.length - 1)
            TextButton(
              onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
              child: Text(
                'Already have an account? Sign in',
                style: TeslaTheme.textTheme.bodyMedium?.copyWith(
                  color: TeslaTheme.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class OnboardingPage {
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final LinearGradient gradient;

  OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.gradient,
  });
} 