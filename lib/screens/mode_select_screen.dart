import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';
import '../services/headphone_checker.dart';

class ModeSelectScreen extends StatefulWidget {
  const ModeSelectScreen({super.key});

  @override
  State<ModeSelectScreen> createState() => _ModeSelectScreenState();
}

class _ModeSelectScreenState extends State<ModeSelectScreen> with TickerProviderStateMixin {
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
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: _buildHeader(isDark),
            ),
            
            // Mode selection
            SliverToBoxAdapter(
              child: _buildModeSelection(isDark),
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
            'Choose Test Mode',
            style: isDark ? TeslaTheme.textTheme.displaySmall : LightTheme.textTheme.displaySmall,
          ).animate(controller: _fadeController).fadeIn(),
          
          const SizedBox(height: 8),
          
          Text(
            'Select the type of hearing assessment you want to take',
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

  Widget _buildModeSelection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildModeCard(
            title: 'Game Mode',
            subtitle: 'Interactive gaming assessment',
            description: 'Fun and engaging hearing test through interactive games and challenges.',
            icon: Icons.sports_esports,
            gradient: isDark ? TeslaTheme.primaryGradient : LightTheme.primaryGradient,
            onTap: () async {
              final allowed = await HeadphoneChecker.ensureHeadphonesConnected(context);
              if (allowed) {
                // Proceed to quiz only when headphones are confirmed (or on web)
                // ignore: use_build_context_synchronously
                Navigator.pushNamed(context, '/quiz', arguments: 'game');
              }
            },
          ),
          
          const SizedBox(height: 20),
          
          _buildModeCard(
            title: 'Clinical Mode',
            subtitle: 'Professional medical assessment',
            description: 'Clinical-grade testing with professional accuracy and detailed medical reports.',
            icon: Icons.medical_services,
            gradient: isDark
                ? const LinearGradient(
                    colors: [TeslaTheme.accent, Color(0xFFFF8A65)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : const LinearGradient(
                    colors: [LightTheme.accent, Color(0xFFFFC68A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            onTap: () async {
              final allowed = await HeadphoneChecker.ensureHeadphonesConnected(context);
              if (allowed) {
                // ignore: use_build_context_synchronously
                Navigator.pushNamed(context, '/quiz', arguments: 'clinic');
              }
            },
          ),
        ],
      ),
    ).animate(controller: _slideController).slideY(begin: 0.3, end: 0);
  }

  Widget _buildModeCard({
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required LinearGradient gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: TeslaTheme.cardShadow,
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
                    color: Colors.white,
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
                        style: TeslaTheme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TeslaTheme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: TeslaTheme.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              description,
              style: TeslaTheme.textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 