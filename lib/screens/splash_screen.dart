import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';
import '../widgets/premium_animations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late AnimationController _rotateController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _rotateController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
    
    _startAnimations();
    _navigateToNext();
  }

  void _startAnimations() {
    if (mounted) {
      _fadeController.forward();
    }
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _scaleController.forward();
      }
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        _slideController.forward();
      }
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) {
        _pulseController.repeat();
        _rotateController.repeat();
      }
    });
  }

  void _navigateToNext() {
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/auth');
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? TeslaTheme.background : LightTheme.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? TeslaTheme.backgroundGradient
              : LightTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Background animated elements
              _buildBackgroundElements(isDark),
              
              // Main content with premium animations
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo with premium animation
                    _buildLogo(isDark)
                        .animate()
                        .fade(duration: 800.ms, delay: 200.ms)
                        .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), duration: 1000.ms, delay: 400.ms),
                    
                    const SizedBox(height: 40),
                    
                    // App name with slide animation
                    _buildAppName(isDark)
                        .animate()
                        .fade(duration: 600.ms, delay: 600.ms)
                        .slideY(begin: 0.3, end: 0, duration: 800.ms, delay: 600.ms),
                    
                    const SizedBox(height: 20),
                    
                    // Tagline with fade animation
                    _buildTagline(isDark)
                        .animate()
                        .fade(duration: 800.ms, delay: 1000.ms)
                        .slideY(begin: 0.2, end: 0, duration: 600.ms, delay: 1000.ms),
                    
                    const SizedBox(height: 60),
                    
                    // Loading indicator with premium style
                    _buildLoadingIndicator(isDark)
                        .animate()
                        .fade(duration: 600.ms, delay: 1200.ms)
                        .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1), duration: 800.ms, delay: 1200.ms),
                  ],
                ),
              ),
              
              // Bottom signature with premium animation
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: _buildSignature(isDark)
                    .animate()
                    .fade(duration: 1000.ms, delay: 1500.ms)
                    .slideY(begin: 0.5, end: 0, duration: 800.ms, delay: 1500.ms),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundElements(bool isDark) {
    return Stack(
      children: [
        // Floating geometric shapes
        Positioned(
          top: 100,
          left: 50,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: (isDark ? TeslaTheme.primary : LightTheme.primary).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
          ).animate(controller: _rotateController)
            .rotate(duration: 3000.ms, begin: 0, end: 0.1)
            .then()
            .rotate(duration: 3000.ms, begin: 0.1, end: 0),
        ),
        
        Positioned(
          top: 200,
          right: 80,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (isDark ? TeslaTheme.accent : LightTheme.accent).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
          ).animate(controller: _pulseController)
            .scale(duration: 2000.ms, begin: const Offset(1, 1), end: const Offset(1.3, 1.3))
            .then()
            .scale(duration: 2000.ms, begin: const Offset(1.3, 1.3), end: const Offset(1, 1)),
        ),
        
        Positioned(
          bottom: 200,
          left: 100,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: (isDark ? TeslaTheme.secondary : LightTheme.secondary).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
          ).animate(controller: _rotateController)
            .rotate(duration: 4000.ms, begin: 0, end: -0.1)
            .then()
            .rotate(duration: 4000.ms, begin: -0.1, end: 0),
        ),
      ],
    );
  }

  Widget _buildLogo(bool isDark) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        gradient: isDark 
          ? const LinearGradient(
              colors: [Color(0xFFFF6B9D), Color(0xFFFF8E53)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : const LinearGradient(
              colors: [Color(0xFF3B82F6), Color(0xFF10B981)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: (isDark ? TeslaTheme.primary : LightTheme.primary).withValues(alpha: 0.3),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: const Icon(
        Icons.hearing,
        color: Colors.white,
        size: 60,
      ),
    ).animate(controller: _scaleController)
      .scale(duration: 1000.ms, begin: const Offset(0, 0), end: const Offset(1, 1))
      .then()
      .animate(controller: _pulseController)
      .shimmer(duration: 2000.ms, color: Colors.white.withValues(alpha: 0.3))
      .then()
      .shimmer(duration: 2000.ms, color: Colors.white.withValues(alpha: 0.3));
  }

  Widget _buildAppName(bool isDark) {
    return Text(
      'ECHO',
      style: (isDark ? TeslaTheme.textTheme.displayLarge : LightTheme.textTheme.displayLarge)?.copyWith(
        fontWeight: FontWeight.w900,
        letterSpacing: -2,
        color: isDark ? Colors.white : LightTheme.textPrimary,
      ),
    ).animate(controller: _slideController)
      .slideY(begin: 0.5, end: 0, duration: 800.ms)
      .fadeIn(duration: 800.ms);
  }

  Widget _buildTagline(bool isDark) {
    return Text(
      'Hearing Health Redefined',
      style: (isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall)?.copyWith(
        color: isDark ? Colors.white.withValues(alpha: 0.8) : TeslaTheme.textSecondary,
        fontWeight: FontWeight.w300,
        letterSpacing: 1,
      ),
    ).animate(controller: _fadeController)
      .fadeIn(delay: const Duration(milliseconds: 600))
      .slideY(begin: 0.3, end: 0, duration: 800.ms);
  }

  Widget _buildLoadingIndicator(bool isDark) {
    return Column(
      children: [
        // Tesla-style loading dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: isDark ? TeslaTheme.primary : LightTheme.primary,
                shape: BoxShape.circle,
              ),
            ).animate(controller: _pulseController)
              .scale(
                duration: 600.ms,
                begin: const Offset(1, 1),
                end: const Offset(1.5, 1.5),
                delay: Duration(milliseconds: index * 200),
              )
              .then()
              .scale(
                duration: 600.ms,
                begin: const Offset(1.5, 1.5),
                end: const Offset(1, 1),
              );
          }).toList(),
        ),
        
        const SizedBox(height: 20),
        
        // Loading text
        Text(
          'Initializing...',
          style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
            color: isDark ? Colors.white.withValues(alpha: 0.6) : TeslaTheme.textTertiary,
            letterSpacing: 0.5,
          ),
        ).animate(controller: _fadeController)
          .fadeIn(delay: const Duration(milliseconds: 1200)),
      ],
    );
  }

  Widget _buildSignature(bool isDark) {
    return Column(
      children: [
        Text(
          'Powered by AI Technology',
          style: (isDark ? TeslaTheme.textTheme.bodySmall : LightTheme.textTheme.bodySmall)?.copyWith(
            color: isDark ? Colors.white.withValues(alpha: 0.4) : TeslaTheme.textTertiary,
            letterSpacing: 1,
          ),
        ).animate(controller: _fadeController)
          .fadeIn(delay: const Duration(milliseconds: 1500)),
        
        const SizedBox(height: 8),
        
        Container(
          width: 40,
          height: 2,
          decoration: BoxDecoration(
            gradient: isDark 
              ? TeslaTheme.primaryGradient
              : LightTheme.primaryGradient,
            borderRadius: BorderRadius.circular(1),
          ),
        ).animate(controller: _slideController)
          .slideX(begin: -0.5, end: 0, duration: 800.ms, delay: const Duration(milliseconds: 1200)),
      ],
    );
  }
}
