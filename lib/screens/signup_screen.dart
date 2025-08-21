import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';
import '../services/firebase_auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;
  bool _agreedToTerms = false;
  
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _pulseController;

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
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _slideController.forward();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _isPasswordVisible = !_isPasswordVisible;
    });
  }

  void _toggleConfirmPasswordVisibility() {
    setState(() {
      _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
    });
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to the Terms of Service and Privacy Policy'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Create user with Firebase Auth
      final user = await _authService.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (user != null) {
        // Set Firebase Auth displayName so it is available without Firestore reads
        try {
          await user.updateDisplayName(_nameController.text.trim());
        } catch (_) {}

        // Fire-and-forget profile write so UI isn't blocked
        _firestore
            .collection('users')
            .doc(user.uid)
            .set({
              'name': _nameController.text.trim(),
              'email': _emailController.text.trim(),
              'createdAt': FieldValue.serverTimestamp(),
              'lastLogin': FieldValue.serverTimestamp(),
              'profileCompleted': false,
            }, SetOptions(merge: true))
            .timeout(const Duration(seconds: 5))
            .catchError((_) {});

        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          // Navigate immediately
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
                const SizedBox(height: 20),
                
                // Header section
                _buildHeader(),
                
                const SizedBox(height: 40),
                
                // Signup form
                _buildSignupForm(),
                
                const SizedBox(height: 24),
                
                // Terms and conditions
                _buildTermsSection(),
                
                const SizedBox(height: 32),
                
                // Signup button
                _buildSignupButton(),
                
                const SizedBox(height: 32),
                
                // Divider
                _buildDivider(),
                
                const SizedBox(height: 32),
                
                // Login section
                _buildLoginSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Back button
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: TeslaTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: TeslaTheme.border),
          ),
          child: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back,
              color: TeslaTheme.textPrimary,
              size: 24,
            ),
          ),
        ),
        
        const SizedBox(height: 32),
        
        // Welcome text
        Text(
          'Create your account',
          style: TeslaTheme.textTheme.displaySmall,
        ).animate(controller: _fadeController).fadeIn(),
        
        const SizedBox(height: 8),
        
        Text(
          'Join ECHO for personalized hearing health',
          style: TeslaTheme.textTheme.bodyLarge?.copyWith(
            color: TeslaTheme.textSecondary,
          ),
        ).animate(controller: _fadeController).fadeIn(
          delay: const Duration(milliseconds: 200),
        ),
      ],
    );
  }

  Widget _buildSignupForm() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        // Name field
        TextFormField(
          controller: _nameController,
          style: isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your name';
            }
            if (value.length < 2) {
              return 'Name must be at least 2 characters';
            }
            return null;
          },
          decoration: InputDecoration(
            labelText: 'Full Name',
            prefixIcon: Icon(
              Icons.person_outline,
              color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
            ),
          ),
        ).animate(controller: _slideController).slideY(
          begin: 0.3,
          end: 0,
          curve: Curves.easeOutCubic,
        ),
        
        const SizedBox(height: 20),
        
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
          delay: const Duration(milliseconds: 100),
        ),
        
        const SizedBox(height: 20),
        
        // Password field
        TextFormField(
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          style: isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a password';
            }
            if (value.length < 8) {
              return 'Password must be at least 8 characters';
            }
            if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(value)) {
              return 'Password must contain uppercase, lowercase, and number';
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
          delay: const Duration(milliseconds: 200),
        ),
        
        const SizedBox(height: 20),
        
        // Confirm Password field
        TextFormField(
          controller: _confirmPasswordController,
          obscureText: !_isConfirmPasswordVisible,
          style: isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please confirm your password';
            }
            if (value != _passwordController.text) {
              return 'Passwords do not match';
            }
            return null;
          },
          decoration: InputDecoration(
            labelText: 'Confirm Password',
            prefixIcon: Icon(
              Icons.lock_outline,
              color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
            ),
            suffixIcon: IconButton(
              onPressed: _toggleConfirmPasswordVisibility,
              icon: Icon(
                _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
              ),
            ),
          ),
        ).animate(controller: _slideController).slideY(
          begin: 0.3,
          end: 0,
          curve: Curves.easeOutCubic,
          delay: const Duration(milliseconds: 300),
        ),
      ],
    );
  }

  Widget _buildTermsSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: _agreedToTerms,
          onChanged: (value) {
            setState(() {
              _agreedToTerms = value ?? false;
            });
          },
          activeColor: TeslaTheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: 'I agree to the ',
              style: TeslaTheme.textTheme.bodyMedium?.copyWith(
                color: TeslaTheme.textSecondary,
              ),
              children: [
                TextSpan(
                  text: 'Terms of Service',
                  style: TeslaTheme.textTheme.bodyMedium?.copyWith(
                    color: TeslaTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: ' and ',
                  style: TeslaTheme.textTheme.bodyMedium?.copyWith(
                    color: TeslaTheme.textSecondary,
                  ),
                ),
                TextSpan(
                  text: 'Privacy Policy',
                  style: TeslaTheme.textTheme.bodyMedium?.copyWith(
                    color: TeslaTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ).animate(controller: _slideController).slideY(
      begin: 0.3,
      end: 0,
      curve: Curves.easeOutCubic,
      delay: const Duration(milliseconds: 400),
    );
  }

  Widget _buildSignupButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleSignup,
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
                'Create Account',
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
      delay: const Duration(milliseconds: 500),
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

  Widget _buildLoginSection() {
    return Column(
      children: [
        Text(
          "Already have an account?",
          style: TeslaTheme.textTheme.bodyMedium?.copyWith(
            color: TeslaTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          child: Text(
            'Sign in',
            style: TeslaTheme.textTheme.labelLarge?.copyWith(
              color: TeslaTheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ).animate(controller: _slideController).slideY(
      begin: 0.3,
      end: 0,
      curve: Curves.easeOutCubic,
      delay: const Duration(milliseconds: 600),
    );
  }
} 