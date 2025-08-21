import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  int _selectedFilter = 0;
  final List<String> _filters = ['All', 'Tests', 'Health', 'System'];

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
              child: _buildHeader(),
            ),
            
            // Filter tabs
            SliverToBoxAdapter(
              child: _buildFilterTabs(),
            ),
            
            // Notifications list
            SliverToBoxAdapter(
              child: _buildNotificationsList(),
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

  Widget _buildHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
        padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
        children: [
              Text(
                'Notifications',
                style: isDark ? TeslaTheme.textTheme.displaySmall : LightTheme.textTheme.displaySmall,
              ).animate(controller: _fadeController).fadeIn(),
              
              const SizedBox(height: 4),
              
              Text(
                'Stay updated with your hearing health',
                style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                  color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                ),
              ).animate(controller: _fadeController).fadeIn(
                delay: const Duration(milliseconds: 200),
              ),
            ],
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
                // Mark all as read
              },
              icon: Icon(
                Icons.done_all,
                color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
          _filters.length,
          (index) => Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilter = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedFilter == index 
                    ? (isDark ? TeslaTheme.primary : LightTheme.primary) 
                    : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _filters[index],
                  textAlign: TextAlign.center,
                  style: (isDark ? TeslaTheme.textTheme.labelMedium : LightTheme.textTheme.labelMedium)?.copyWith(
                    color: _selectedFilter == index 
                      ? Colors.white 
                      : (isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary),
                    fontWeight: _selectedFilter == index 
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

  Widget _buildNotificationsList() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildNotificationCard(
            title: 'Hearing Test Completed',
            message: 'Your latest hearing test results are ready. Tap to view detailed report.',
            time: '2 hours ago',
            type: NotificationType.test,
            isUnread: true,
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            title: 'LISA Recommendation',
            message: 'Based on your recent test, LISA suggests scheduling a follow-up appointment.',
            time: 'Yesterday',
            type: NotificationType.health,
            isUnread: true,
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            title: 'Weekly Progress Report',
            message: 'Your hearing health has improved by 5% this week. Keep up the great work!',
            time: '2 days ago',
            type: NotificationType.health,
            isUnread: false,
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            title: 'App Update Available',
            message: 'New features and improvements are available. Update now for the best experience.',
            time: '3 days ago',
            type: NotificationType.system,
            isUnread: false,
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            title: 'Doctor Appointment Reminder',
            message: 'You have an appointment with Dr. Sarah Johnson tomorrow at 2:00 PM.',
            time: '1 week ago',
            type: NotificationType.health,
            isUnread: false,
            onTap: () {},
          ),
        ],
      ),
    ).animate(controller: _slideController).slideY(begin: 0.3, end: 0, delay: const Duration(milliseconds: 100));
  }

  Widget _buildNotificationCard({
    required String title,
    required String message,
    required String time,
    required NotificationType type,
    required bool isUnread,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? TeslaTheme.surface : const Color(0xFFE0F2FE),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? TeslaTheme.border : LightTheme.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notification icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getNotificationColor(type).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getNotificationIcon(type),
                color: isDark ? _getNotificationColor(type) : Colors.black,
                size: 24,
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Notification content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: (isDark ? TeslaTheme.textTheme.titleMedium : LightTheme.textTheme.titleMedium)?.copyWith(
                            color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
                            fontWeight: isUnread ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: TeslaTheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                      color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        time,
                        style: TeslaTheme.textTheme.bodySmall?.copyWith(
                          color: TeslaTheme.textTertiary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getNotificationColor(type).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getNotificationTypeText(type),
                          style: (isDark ? TeslaTheme.textTheme.labelSmall : LightTheme.textTheme.labelSmall)?.copyWith(
                            color: isDark ? _getNotificationColor(type) : Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
            ),
          ),
        ],
        ),
      ),
    );
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.test:
        return TeslaTheme.primary;
      case NotificationType.health:
        return TeslaTheme.success;
      case NotificationType.system:
        return TeslaTheme.warning;
    }
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.test:
        return Icons.hearing;
      case NotificationType.health:
        return Icons.favorite;
      case NotificationType.system:
        return Icons.settings;
    }
  }

  String _getNotificationTypeText(NotificationType type) {
    switch (type) {
      case NotificationType.test:
        return 'Test';
      case NotificationType.health:
        return 'Health';
      case NotificationType.system:
        return 'System';
    }
  }
}

enum NotificationType {
  test,
  health,
  system,
} 