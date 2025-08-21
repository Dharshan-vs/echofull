import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';

class HomeOnboardScreen extends StatefulWidget {
  const HomeOnboardScreen({super.key});

  @override
  State<HomeOnboardScreen> createState() => _HomeOnboardScreenState();
}

class _HomeOnboardScreenState extends State<HomeOnboardScreen> with TickerProviderStateMixin {
  bool _showMain = false;
  late AnimationController _fadeController;
  late AnimationController _slideController;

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
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: !_showMain
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // App logo/icon
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          gradient: isDark ? TeslaTheme.primaryGradient : LightTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: isDark ? TeslaTheme.cardShadow : LightTheme.cardShadow,
                        ),
                        child: Icon(
                          Icons.hearing,
                          color: Colors.white,
                          size: 60,
                        ),
                      ).animate(controller: _fadeController).scale(duration: 800.ms),
                      
                      const SizedBox(height: 32),
                      
                      Text(
                        'Welcome to ECHO',
                        style: isDark ? TeslaTheme.textTheme.displayMedium : LightTheme.textTheme.displayMedium,
                        textAlign: TextAlign.center,
                      ).animate(controller: _fadeController).fadeIn(delay: const Duration(milliseconds: 200)),
                      
                      const SizedBox(height: 16),
                      
                      Text(
                        'Your journey to better hearing health starts here',
                        style: (isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge)?.copyWith(
                          color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ).animate(controller: _fadeController).fadeIn(delay: const Duration(milliseconds: 400)),
                      
                      const SizedBox(height: 32),
                      
                      ElevatedButton.icon(
                        onPressed: () => setState(() => _showMain = true),
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Start'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? TeslaTheme.primary : LightTheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ).animate(controller: _slideController).slideY(begin: 0.5, end: 0),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.account_circle,
                        size: 80,
                        color: isDark ? TeslaTheme.primary : LightTheme.primary,
                      ).animate(controller: _fadeController).fadeIn(),
                      
                      const SizedBox(height: 32),
                      
                      Text(
                        'Choose Your Path',
                        style: isDark ? TeslaTheme.textTheme.headlineMedium : LightTheme.textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ).animate(controller: _fadeController).fadeIn(delay: const Duration(milliseconds: 200)),
                      
                      const SizedBox(height: 32),
                      
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark ? TeslaTheme.primary : LightTheme.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            'Login',
                            style: (isDark ? TeslaTheme.textTheme.titleMedium : LightTheme.textTheme.titleMedium)?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ).animate(controller: _slideController).slideY(begin: 0.5, end: 0),
                      
                      const SizedBox(height: 16),
                      
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pushReplacementNamed(context, '/signup'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark ? TeslaTheme.primary : LightTheme.primary,
                            side: BorderSide(color: isDark ? TeslaTheme.primary : LightTheme.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            'Sign Up',
                            style: (isDark ? TeslaTheme.textTheme.titleMedium : LightTheme.textTheme.titleMedium)?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ).animate(controller: _slideController).slideY(begin: 0.5, end: 0, delay: const Duration(milliseconds: 200)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
} 