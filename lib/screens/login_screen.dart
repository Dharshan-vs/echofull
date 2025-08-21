import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';
import '../services/firebase_auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  late AnimationController _fadeController;
  late AnimationController _slideController;

  final FirebaseAuthService _authService = FirebaseAuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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
    _emailController.dispose();
    _passwordController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _isPasswordVisible = !_isPasswordVisible;
    });
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Authenticate with Firebase
      final user = await _authService.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (user != null) {
        // Fire-and-forget lastLogin write so UI isn't blocked
        _firestore
            .collection('users')
            .doc(user.uid)
            .set({
              'lastLogin': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true))
            .timeout(const Duration(seconds: 5))
            .catchError((_) {});

        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          // Navigate to main app immediately
          Navigator.pushReplacementNamed(context, '/main');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? TeslaTheme.background : LightTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                
                // Header section
                _buildHeader(),
                
                const SizedBox(height: 48),
                
                // Login form
                _buildLoginForm(),
                
                const SizedBox(height: 32),
                
                // Forgot password
                _buildForgotPassword(),
                
                const SizedBox(height: 32),
                
                // Login button
                _buildLoginButton(),
                
                const SizedBox(height: 32),
                
                // Divider
                _buildDivider(),
                
                const SizedBox(height: 32),
                
                // Sign up section
                _buildSignUpSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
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
        
        // Welcome text
        Text(
          'Welcome back',
          style: isDark ? TeslaTheme.textTheme.displaySmall : LightTheme.textTheme.displaySmall,
        ).animate(controller: _fadeController).fadeIn(),
        
        const SizedBox(height: 8),
        
        Text(
          'Sign in to your ECHO account',
          style: (isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge)?.copyWith(
            color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
          ),
        ).animate(controller: _fadeController).fadeIn(
          delay: const Duration(milliseconds: 200),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        // Email field
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your email';
            }
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'Please enter a valid email';
            }
            return null;
          },
          decoration: InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(
              Icons.email_outlined,
              color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
            ),
          ),
        ).animate(controller: _slideController).slideY(
          begin: 0.3,
          end: 0,
          curve: Curves.easeOutCubic,
        ),
        
        const SizedBox(height: 20),
        
        // Password field
        TextFormField(
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          style: isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your password';
            }
            if (value.length < 6) {
              return 'Password must be at least 6 characters';
            }
            return null;
          },
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: Icon(
              Icons.lock_outline,
              color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
            ),
            suffixIcon: IconButton(
              onPressed: _togglePasswordVisibility,
              icon: Icon(
                _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
              ),
            ),
          ),
        ).animate(controller: _slideController).slideY(
          begin: 0.3,
          end: 0,
          curve: Curves.easeOutCubic,
          delay: const Duration(milliseconds: 100),
        ),
      ],
    );
  }

  Widget _buildForgotPassword() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () => Navigator.pushNamed(context, '/forgot-password'),
        child: Text(
          'Forgot password?',
          style: TeslaTheme.textTheme.bodyMedium?.copyWith(
            color: TeslaTheme.primary,
          ),
        ),
      ),
    ).animate(controller: _slideController).slideY(
      begin: 0.3,
      end: 0,
      curve: Curves.easeOutCubic,
      delay: const Duration(milliseconds: 200),
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: TeslaTheme.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                'Sign In',
                style: TeslaTheme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    ).animate(controller: _slideController).slideY(
      begin: 0.3,
      end: 0,
      curve: Curves.easeOutCubic,
      delay: const Duration(milliseconds: 300),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: TeslaTheme.border,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'or',
            style: TeslaTheme.textTheme.bodyMedium?.copyWith(
              color: TeslaTheme.textTertiary,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: TeslaTheme.border,
          ),
        ),
      ],
    );
  }

  Widget _buildSignUpSection() {
    return Center(
      child: Column(
        children: [
          Text(
            "Don't have an account?",
            style: TeslaTheme.textTheme.bodyMedium?.copyWith(
              color: TeslaTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/signup'),
            child: Text(
              'Create account',
              style: TeslaTheme.textTheme.labelLarge?.copyWith(
                color: TeslaTheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ).animate(controller: _slideController).slideY(
      begin: 0.3,
      end: 0,
      curve: Curves.easeOutCubic,
      delay: const Duration(milliseconds: 400),
    );
  }
} 