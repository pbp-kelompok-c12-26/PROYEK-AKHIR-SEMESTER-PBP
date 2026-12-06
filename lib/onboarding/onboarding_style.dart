import 'package:flutter/material.dart';

import '../digital_wardrobe/wardrobe_theme.dart';

/// Warna, gradien, dan ukuran teks onboarding (static/home/css/home.css).
/// Token warnanya sama dengan website, jadi dipakai dari [WdColors].
class Onb {
  /// Breakpoint Tailwind: sm (640px) dan lg (1024px).
  static bool isSm(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 640;
  static bool isLg(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1024;

  static const font = 'Poppins';

  /// linear-gradient(to bottom right, berry, holo-lilac, holo-blue)
  static const berryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [WdColors.berry, WdColors.holoLilac, WdColors.holoBlue],
  );

  /// .home-progress--current: linear-gradient(to right, ...)
  static const progressGradient = LinearGradient(
    colors: [WdColors.berry, WdColors.holoLilac, WdColors.holoBlue],
  );

  /// .home-holo-text: linear-gradient(100deg, #AF3F5F, #C46AA6 45%, #6063B4)
  static const holoTextGradient = LinearGradient(
    begin: Alignment(-1, -0.18),
    end: Alignment(1, 0.18),
    colors: [Color(0xFFAF3F5F), Color(0xFFC46AA6), Color(0xFF6063B4)],
    stops: [0, 0.45, 1],
  );

  /// rgb(23 31 99 / x): navy transparan untuk garis tepi.
  static Color navy(double alpha) => WdColors.navy.withValues(alpha: alpha);
  static Color white(double alpha) => Colors.white.withValues(alpha: alpha);

  static TextStyle text(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = WdColors.navy,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: font,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  /// .home-eyebrow.home-eyebrow--plum (11px, 12px mulai sm, letter-spacing .28em)
  static TextStyle eyebrow(BuildContext context) {
    final size = isSm(context) ? 12.0 : 11.0;
    return text(
      size,
      weight: FontWeight.w600,
      color: WdColors.plum,
      letterSpacing: size * 0.28,
      height: isSm(context) ? 16 / 12 : null,
    );
  }
}
