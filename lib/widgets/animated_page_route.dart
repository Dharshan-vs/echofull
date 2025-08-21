import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

enum PageTransitionType { 
  fade, 
  slide, 
  scale, 
  slideUp, 
  slideDown, 
  slideLeft, 
  slideRight,
  scaleFade,
  slideScale,
  premiumSlide,
  premiumFade,
  premiumScale
}

class AnimatedPageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final PageTransitionType type;
  final Duration? customDuration;
  
  AnimatedPageRoute({
    required this.child, 
    this.type = PageTransitionType.premiumSlide,
    this.customDuration,
  }) : super(
    pageBuilder: (context, animation, secondaryAnimation) => child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curvedAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOutCubic,
        reverseCurve: Curves.easeInOutCubic,
      );

      switch (type) {
        case PageTransitionType.fade:
          return FadeTransition(
            opacity: curvedAnimation,
            child: child,
          );
          
        case PageTransitionType.slide:
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0), 
              end: Offset.zero
            ).animate(curvedAnimation),
            child: child,
          );
          
        case PageTransitionType.scale:
          return ScaleTransition(
            scale: curvedAnimation,
            child: child,
          );
          
        case PageTransitionType.slideUp:
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1), 
              end: Offset.zero
            ).animate(curvedAnimation),
            child: child,
          );
          
        case PageTransitionType.slideDown:
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -1), 
              end: Offset.zero
            ).animate(curvedAnimation),
            child: child,
          );
          
        case PageTransitionType.slideLeft:
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(-1, 0), 
              end: Offset.zero
            ).animate(curvedAnimation),
            child: child,
          );
          
        case PageTransitionType.slideRight:
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0), 
              end: Offset.zero
            ).animate(curvedAnimation),
            child: child,
          );
          
        case PageTransitionType.scaleFade:
          return FadeTransition(
            opacity: curvedAnimation,
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.8,
                end: 1.0,
              ).animate(curvedAnimation),
              child: child,
            ),
          );
          
        case PageTransitionType.slideScale:
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1), 
              end: Offset.zero
            ).animate(curvedAnimation),
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.95,
                end: 1.0,
              ).animate(curvedAnimation),
              child: child,
            ),
          );
          
        case PageTransitionType.premiumSlide:
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05), 
              end: Offset.zero
            ).animate(CurvedAnimation(
              parent: animation,
              curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
            )),
            child: FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
              ),
              child: child,
            ),
          );
          
        case PageTransitionType.premiumFade:
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.98,
                end: 1.0,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
              )),
              child: child,
            ),
          );
          
        case PageTransitionType.premiumScale:
          return ScaleTransition(
            scale: Tween<double>(
              begin: 0.9,
              end: 1.0,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.elasticOut,
            )),
            child: FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            ),
          );
      }
    },
    transitionDuration: customDuration ?? const Duration(milliseconds: 400),
    reverseTransitionDuration: customDuration ?? const Duration(milliseconds: 300),
  );
} 