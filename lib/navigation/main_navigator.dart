import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/profile_screen.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;
  
  final List<Widget> _pages = const [
    HomeScreen(),
    ReportsScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
      _animationController.forward().then((_) {
        _animationController.reverse();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.1, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              )),
              child: child,
            ),
          );
        },
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          // Use the indigo gradient (like the image) in light mode; solid surface in dark mode
          gradient: Theme.of(context).brightness == Brightness.light
              ? LightTheme.primaryGradient
              : null,
          color: Theme.of(context).brightness == Brightness.light
              ? null
              : TeslaTheme.surface,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).brightness == Brightness.light 
                  ? Colors.white.withValues(alpha: 0.15)
                  : TeslaTheme.border,
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_outlined, Icons.home, 'Home'),
                _buildNavItem(1, Icons.bar_chart_outlined, Icons.bar_chart, 'Reports'),
                _buildNavItem(2, Icons.notifications_outlined, Icons.notifications, 'Notifications'),
                _buildNavItem(3, Icons.person_outline, Icons.person, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData unselectedIcon, IconData selectedIcon, String label) {
    final isSelected = _currentIndex == index;
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    
    return GestureDetector(
      onTap: () => _onTabTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected 
              ? (isLightMode 
                  ? Colors.white.withValues(alpha: 0.14) // Slightly stronger on gradient
                  : TeslaTheme.primary.withValues(alpha: 0.1))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              duration: const Duration(milliseconds: 200),
              scale: isSelected ? 1.2 : 1.0,
              child: Icon(
                isSelected ? selectedIcon : unselectedIcon,
                color: isLightMode
                    ? (isSelected 
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.9))
                    : (isSelected ? TeslaTheme.primary : TeslaTheme.textTertiary),
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: (isLightMode ? LightTheme.textTheme.labelSmall : TeslaTheme.textTheme.labelSmall)?.copyWith(
                color: isLightMode
                    ? (isSelected 
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.9))
                    : (isSelected ? TeslaTheme.primary : TeslaTheme.textTertiary),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ) ?? const TextStyle(),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
