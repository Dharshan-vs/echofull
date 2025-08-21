import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Premium animation mixin for consistent animations across screens
mixin PremiumAnimations {
  // Stagger animation delays
  static const Duration staggerDelay = Duration(milliseconds: 100);
  static const Duration fastDelay = Duration(milliseconds: 50);
  static const Duration slowDelay = Duration(milliseconds: 200);

  // Animation durations
  static const Duration durationFast = Duration(milliseconds: 200);
  static const Duration durationMedium = Duration(milliseconds: 400);
  static const Duration durationSlow = Duration(milliseconds: 600);

  // Premium entrance animations
  static List<Effect> get entranceAnimation => [
    const FadeEffect(duration: durationMedium),
    const SlideEffect(
      begin: Offset(0, 0.1),
      end: Offset.zero,
      duration: durationMedium,
      curve: Curves.easeOutCubic,
    ),
  ];

  // Staggered list entrance
  static List<Effect> get staggeredEntrance => [
    const FadeEffect(duration: durationMedium),
    const SlideEffect(
      begin: Offset(0, 0.2),
      end: Offset.zero,
      duration: durationMedium,
      curve: Curves.easeOutCubic,
    ),
  ];

  // Card entrance animation
  static List<Effect> get cardEntrance => [
    const FadeEffect(duration: durationMedium),
    const SlideEffect(
      begin: Offset(0, 0.15),
      end: Offset.zero,
      duration: durationMedium,
      curve: Curves.easeOutCubic,
    ),
  ];

  // Loading pulse animation
  static List<Effect> get loadingPulse => [
    const FadeEffect(
      begin: 0.6,
      end: 1.0,
      duration: Duration(milliseconds: 800),
    ),
  ];

  // Shimmer animation
  static List<Effect> get shimmerAnimation => [
    const ShimmerEffect(
      duration: Duration(milliseconds: 1500),
      color: Color(0x80FFFFFF),
      angle: 45,
    ),
  ];

  // Slide in from right
  static List<Effect> get slideInRight => [
    const FadeEffect(duration: durationMedium),
    const SlideEffect(
      begin: Offset(1, 0),
      end: Offset.zero,
      duration: durationMedium,
      curve: Curves.easeOutCubic,
    ),
  ];

  // Slide in from left
  static List<Effect> get slideInLeft => [
    const FadeEffect(duration: durationMedium),
    const SlideEffect(
      begin: Offset(-1, 0),
      end: Offset.zero,
      duration: durationMedium,
      curve: Curves.easeOutCubic,
    ),
  ];

  // Slide in from bottom
  static List<Effect> get slideInBottom => [
    const FadeEffect(duration: durationMedium),
    const SlideEffect(
      begin: Offset(0, 1),
      end: Offset.zero,
      duration: durationMedium,
      curve: Curves.easeOutCubic,
    ),
  ];

  // Slide in from top
  static List<Effect> get slideInTop => [
    const FadeEffect(duration: durationMedium),
    const SlideEffect(
      begin: Offset(0, -1),
      end: Offset.zero,
      duration: durationMedium,
      curve: Curves.easeOutCubic,
    ),
  ];

  // Rotate in animation
  static List<Effect> get rotateIn => [
    const FadeEffect(duration: durationMedium),
    const RotateEffect(
      begin: -10,
      end: 0,
      duration: durationMedium,
      curve: Curves.easeOutCubic,
    ),
  ];

  // Error shake animation
  static List<Effect> get errorShake => [
    const SlideEffect(
      begin: Offset(0, 0),
      end: Offset(-0.02, 0),
      duration: Duration(milliseconds: 100),
      curve: Curves.easeInOut,
    ),
    const SlideEffect(
      begin: Offset(-0.02, 0),
      end: Offset(0.02, 0),
      duration: Duration(milliseconds: 100),
      curve: Curves.easeInOut,
      delay: Duration(milliseconds: 100),
    ),
    const SlideEffect(
      begin: Offset(0.02, 0),
      end: Offset(-0.02, 0),
      duration: Duration(milliseconds: 100),
      curve: Curves.easeInOut,
      delay: Duration(milliseconds: 200),
    ),
    const SlideEffect(
      begin: Offset(-0.02, 0),
      end: Offset(0, 0),
      duration: Duration(milliseconds: 100),
      curve: Curves.easeInOut,
      delay: Duration(milliseconds: 300),
    ),
  ];
}

/// Premium animated widget wrapper
class PremiumAnimatedWidget extends StatelessWidget {
  final Widget child;
  final List<Effect> effects;
  final Duration? delay;
  final bool autoPlay;

  const PremiumAnimatedWidget({
    super.key,
    required this.child,
    required this.effects,
    this.delay,
    this.autoPlay = true,
  });

  @override
  Widget build(BuildContext context) {
    return child.animate(
      onPlay: (controller) {
        if (autoPlay) controller.repeat();
      },
    ).then(delay: delay).animate(effects: effects);
  }
}

/// Staggered list animation wrapper
class StaggeredList extends StatelessWidget {
  final List<Widget> children;
  final Duration staggerDelay;
  final List<Effect> effects;

  const StaggeredList({
    super.key,
    required this.children,
    this.staggerDelay = const Duration(milliseconds: 100),
    this.effects = const [
      FadeEffect(duration: Duration(milliseconds: 400)),
      SlideEffect(
        begin: Offset(0, 0.2),
        end: Offset.zero,
        duration: Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      ),
    ],
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: children.asMap().entries.map((entry) {
        final index = entry.key;
        final child = entry.value;
        
        return child.animate(delay: staggerDelay * index).animate(effects: effects);
      }).toList(),
    );
  }
}

/// Premium button with animations
class PremiumAnimatedButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final ButtonStyle? style;
  final bool isLoading;

  const PremiumAnimatedButton({
    super.key,
    required this.child,
    this.onPressed,
    this.style,
    this.isLoading = false,
  });

  @override
  State<PremiumAnimatedButton> createState() => _PremiumAnimatedButtonState();
}

class _PremiumAnimatedButtonState extends State<PremiumAnimatedButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: ElevatedButton(
              onPressed: widget.isLoading ? null : widget.onPressed,
              style: widget.style,
              child: widget.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : widget.child,
            ),
          );
        },
      ),
    );
  }
}
