import 'package:flutter/material.dart';

class AppTokens extends ThemeExtension<AppTokens> {
  // Spacing scale (8pt grid)
  final double space4;
  final double space8;
  final double space12;
  final double space16;
  final double space24;
  final double space32;
  final double space48;

  // Radii
  final double radius8;
  final double radius12;
  final double radius16;
  final double radius24;

  // Elevation
  final double elevation0;
  final double elevation1;
  final double elevation2;
  final double elevation4;

  // Durations
  final Duration durFast;
  final Duration durBase;
  final Duration durSlow;

  // Shadows
  final List<BoxShadow> softShadow;

  const AppTokens({
    this.space4 = 4,
    this.space8 = 8,
    this.space12 = 12,
    this.space16 = 16,
    this.space24 = 24,
    this.space32 = 32,
    this.space48 = 48,
    this.radius8 = 8,
    this.radius12 = 12,
    this.radius16 = 16,
    this.radius24 = 24,
    this.elevation0 = 0,
    this.elevation1 = 1,
    this.elevation2 = 2,
    this.elevation4 = 4,
    this.durFast = const Duration(milliseconds: 120),
    this.durBase = const Duration(milliseconds: 200),
    this.durSlow = const Duration(milliseconds: 250),
    this.softShadow = const [
      BoxShadow(color: Color(0x1F000000), blurRadius: 20, offset: Offset(0, 4)),
    ],
  });

  @override
  AppTokens copyWith({
    double? space4,
    double? space8,
    double? space12,
    double? space16,
    double? space24,
    double? space32,
    double? space48,
    double? radius8,
    double? radius12,
    double? radius16,
    double? radius24,
    double? elevation0,
    double? elevation1,
    double? elevation2,
    double? elevation4,
    Duration? durFast,
    Duration? durBase,
    Duration? durSlow,
    List<BoxShadow>? softShadow,
  }) {
    return AppTokens(
      space4: space4 ?? this.space4,
      space8: space8 ?? this.space8,
      space12: space12 ?? this.space12,
      space16: space16 ?? this.space16,
      space24: space24 ?? this.space24,
      space32: space32 ?? this.space32,
      space48: space48 ?? this.space48,
      radius8: radius8 ?? this.radius8,
      radius12: radius12 ?? this.radius12,
      radius16: radius16 ?? this.radius16,
      radius24: radius24 ?? this.radius24,
      elevation0: elevation0 ?? this.elevation0,
      elevation1: elevation1 ?? this.elevation1,
      elevation2: elevation2 ?? this.elevation2,
      elevation4: elevation4 ?? this.elevation4,
      durFast: durFast ?? this.durFast,
      durBase: durBase ?? this.durBase,
      durSlow: durSlow ?? this.durSlow,
      softShadow: softShadow ?? this.softShadow,
    );
  }

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return this;
  }
}


