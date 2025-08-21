import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with TickerProviderStateMixin {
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
            // Header with profile info
            SliverToBoxAdapter(
              child: _buildProfileHeader(),
            ),
            
            // Stats section
            SliverToBoxAdapter(
              child: _buildStatsSection(),
            ),
            
            // Settings section
            SliverToBoxAdapter(
              child: _buildSettingsSection(),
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

  Widget _buildProfileHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Profile avatar and edit button
          Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: TeslaTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: TeslaTheme.cardShadow,
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dharshan',
                      style: isDark ? TeslaTheme.textTheme.headlineMedium : LightTheme.textTheme.headlineMedium,
                    ).animate(controller: _fadeController).fadeIn(),
                    
                    const SizedBox(height: 4),
                    
                    Text(
                      'dharshan@email.com',
                      style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                        color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                      ),
                    ).animate(controller: _fadeController).fadeIn(
                      delay: const Duration(milliseconds: 200),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: TeslaTheme.success.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Premium Member',
                        style: TeslaTheme.textTheme.labelSmall?.copyWith(
                          color: TeslaTheme.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? TeslaTheme.surface : LightTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDark ? TeslaTheme.border : LightTheme.border),
                ),
                child: IconButton(
                  onPressed: () {
                    // Edit profile
                  },
                  icon: Icon(
                    Icons.edit,
                    color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Quick stats
          Row(
            children: [
              Expanded(child: _buildQuickStat('Tests Taken', '24')),
              const SizedBox(width: 16),
              Expanded(child: _buildQuickStat('Days Active', '45')),
              const SizedBox(width: 16),
              Expanded(child: _buildQuickStat('Avg Score', '85%')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isDark ? TeslaTheme.cardGradient : LightTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark ? TeslaTheme.cardShadow : LightTheme.cardShadow,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: (isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall)?.copyWith(
              color: isDark ? TeslaTheme.primary : LightTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: (isDark ? TeslaTheme.textTheme.bodySmall : LightTheme.textTheme.bodySmall)?.copyWith(
              color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate(controller: _slideController).slideY(begin: 0.3, end: 0);
  }

  Widget _buildStatsSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Health Overview',
            style: (isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall)?.copyWith(
              color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: isDark ? TeslaTheme.cardGradient : LightTheme.cardGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: isDark ? TeslaTheme.cardShadow : LightTheme.cardShadow,
            ),
            child: Column(
              children: [
                _buildHealthMetric('Left Ear', '82%', TeslaTheme.primary),
                const SizedBox(height: 16),
                _buildHealthMetric('Right Ear', '88%', TeslaTheme.secondary),
                const SizedBox(height: 16),
                _buildHealthMetric('Overall Score', '85%', TeslaTheme.success),
              ],
            ),
          ),
        ],
      ),
    ).animate(controller: _slideController).slideY(begin: 0.3, end: 0, delay: const Duration(milliseconds: 100));
  }

  Widget _buildHealthMetric(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TeslaTheme.textTheme.bodyMedium?.copyWith(
              color: TeslaTheme.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: TeslaTheme.textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: (isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall)?.copyWith(
              color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildSettingsCard(),
        ],
      ),
    ).animate(controller: _slideController).slideY(begin: 0.3, end: 0, delay: const Duration(milliseconds: 200));
  }

  Widget _buildSettingsCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? TeslaTheme.surface : LightTheme.card, // Sky blue in light mode
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? TeslaTheme.border : LightTheme.border),
      ),
      child: Column(
        children: [
          _buildSettingsItem(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Manage your notification preferences',
            onTap: () {},
          ),
          _buildDivider(),
          _buildSettingsItem(
            icon: Icons.security,
            title: 'Privacy & Security',
            subtitle: 'Control your data and privacy settings',
            onTap: () {},
          ),
          _buildDivider(),
          _buildSettingsItem(
            icon: Icons.help_outline,
            title: 'Help & Support',
            subtitle: 'Get help and contact support',
            onTap: () {},
          ),
          _buildDivider(),
          _buildSettingsItem(
            icon: Icons.info_outline,
            title: 'About ECHO',
            subtitle: 'Version 1.0.0 • Learn more about the app',
            onTap: () {},
          ),
          _buildDivider(),
          _buildSettingsItem(
            icon: Icons.logout,
            title: 'Sign Out',
            subtitle: 'Sign out of your account',
            onTap: () {
              FirebaseAuth.instance.signOut().then((_) {
                Navigator.pushReplacementNamed(context, '/login');
              });
            },
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDestructive
              ? (isDark ? TeslaTheme.error.withValues(alpha: 0.2) : LightTheme.error.withValues(alpha: 0.15))
              : (isDark ? TeslaTheme.primary.withValues(alpha: 0.2) : LightTheme.primary.withValues(alpha: 0.15)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: isDestructive
              ? (isDark ? TeslaTheme.error : LightTheme.error)
              : (isDark ? TeslaTheme.primary : LightTheme.primary),
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: (isDark ? TeslaTheme.textTheme.titleMedium : LightTheme.textTheme.titleMedium)?.copyWith(
          color: isDestructive
              ? (isDark ? TeslaTheme.error : LightTheme.error)
              : (isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
          color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: isDark ? TeslaTheme.textTertiary : LightTheme.textTertiary,
        size: 20,
      ),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 1,
      color: isDark ? TeslaTheme.border : LightTheme.border,
    );
  }
} 