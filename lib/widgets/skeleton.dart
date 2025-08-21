import 'package:flutter/material.dart';

class Skeleton extends StatefulWidget {
  final double height;
  final double width;
  final BorderRadius borderRadius;
  const Skeleton({super.key, this.height = 16, this.width = double.infinity, this.borderRadius = const BorderRadius.all(Radius.circular(8))});

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        final base = Theme.of(context).colorScheme.surface;
        final highlight = base.withValues(alpha: 0.6);
        return Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * t, 0),
              end: Alignment(1 + 2 * t, 0),
              colors: [
                base.withValues(alpha: 0.8),
                highlight,
                base.withValues(alpha: 0.8),
              ],
            ),
          ),
        );
      },
    );
  }
}


