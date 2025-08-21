import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  bool _sent = false;
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _resetPassword() {
    setState(() {
      _sent = true;
    });
    // TODO: Integrate with backend
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? TeslaTheme.background : LightTheme.background,
      appBar: AppBar(
        title: Text(
          'Forgot Password',
          style: isDark ? TeslaTheme.textTheme.headlineMedium : LightTheme.textTheme.headlineMedium,
        ),
        backgroundColor: isDark ? TeslaTheme.surface : LightTheme.surface,
        elevation: 0,
        iconTheme: IconThemeData(
          color: isDark ? TeslaTheme.primary : LightTheme.primary,
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: BoxDecoration(
              gradient: isDark ? TeslaTheme.cardGradient : LightTheme.cardGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: isDark ? TeslaTheme.cardShadow : LightTheme.cardShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.lock_reset,
                  size: 64,
                  color: isDark ? TeslaTheme.primary : LightTheme.primary,
                ).animate(controller: _fadeController).fadeIn(),
                
                const SizedBox(height: 24),
                
                Text(
                  'Reset your password',
                  style: isDark ? TeslaTheme.textTheme.headlineMedium : LightTheme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ).animate(controller: _fadeController).fadeIn(delay: const Duration(milliseconds: 200)),
                
                const SizedBox(height: 12),
                
                Text(
                  'Enter your email address and we\'ll send you a link to reset your password.',
                  style: (isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge)?.copyWith(
                    color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ).animate(controller: _fadeController).fadeIn(delay: const Duration(milliseconds: 400)),
                
                const SizedBox(height: 24),
                
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email, color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? TeslaTheme.border : LightTheme.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? TeslaTheme.border : LightTheme.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: isDark ? TeslaTheme.primary : LightTheme.primary, width: 2),
                    ),
                    labelStyle: TextStyle(color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  style: isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge,
                ).animate(controller: _fadeController).fadeIn(delay: const Duration(milliseconds: 600)),
                
                const SizedBox(height: 24),
                
                ElevatedButton(
                  onPressed: _resetPassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? TeslaTheme.primary : LightTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Reset Password',
                    style: (isDark ? TeslaTheme.textTheme.titleMedium : LightTheme.textTheme.titleMedium)?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ).animate(controller: _fadeController).fadeIn(delay: const Duration(milliseconds: 800)),
                
                if (_sent) ...[
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: TeslaTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: TeslaTheme.primary.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      'A password reset link has been sent to your email.',
                      style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                        color: Colors.green,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ).animate(controller: _fadeController).fadeIn(),
                ],
                
                const SizedBox(height: 16),
                
                TextButton(
                  onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                  child: Text(
                    'Back to Login',
                    style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                      color: isDark ? TeslaTheme.primary : LightTheme.primary,
                    ),
                  ),
                ).animate(controller: _fadeController).fadeIn(delay: const Duration(milliseconds: 1000)),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 