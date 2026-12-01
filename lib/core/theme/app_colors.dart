import 'package:flutter/material.dart';

/// VAIDYA Cobalt-Cyan clinical color palette inspired by the Liquid Floating Bar style.
abstract final class AppColors {
  // Brand & Liquid Cobalt-to-Cyan Spectrum
  static const Color primaryNavy = Color(0xFF0E4DA4);
  static const Color secondaryNavy = Color(0xFF1668D6);
  static const Color liquidDeepCobalt = Color(0xFF0B3F8F);
  static const Color liquidBrightCyan = Color(0xFF00B4EE);
  static const Color medicalTeal = Color(0xFF0096D6);
  static const Color medicalTealSoft = Color(0xFFE6F5FD);

  // Light Surfaces & Text (Frosted ice-white canvas + floating white cards)
  static const Color backgroundLight = Color(0xFFF1F5FA);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color surfaceSubtleLight = Color(0xFFE9F0F8);
  static const Color primaryTextLight = Color(0xFF182230);
  static const Color secondaryTextLight = Color(0xFF5D6D82);
  static const Color borderLight = Color(0xFFE0E8F3);

  // Dark Surfaces & Text
  static const Color backgroundDark = Color(0xFF0B1220);
  static const Color cardDark = Color(0xFF131E30);
  static const Color surfaceSubtleDark = Color(0xFF1B2A42);
  static const Color primaryTextDark = Color(0xFFF1F5F9);
  static const Color secondaryTextDark = Color(0xFF94A3B8);
  static const Color borderDark = Color(0xFF24354F);
  static const Color medicalTealDark = Color(0xFF29C2FF);
  static const Color medicalTealSoftDark = Color(0xFF102A40);

  // Clinical Semantic Accents
  static const Color success = Color(0xFF16865B);
  static const Color successBgLight = Color(0xFFEAF6F0);
  static const Color successBgDark = Color(0xFF133326);

  static const Color warning = Color(0xFFB7791F);
  static const Color warningBgLight = Color(0xFFFEF7E6);
  static const Color warningBgDark = Color(0xFF362811);

  static const Color danger = Color(0xFFC43D3D);
  static const Color dangerBgLight = Color(0xFFFDECEC);
  static const Color dangerBgDark = Color(0xFF3B1818);

  static const Color info = Color(0xFF0E4DA4);
  static const Color infoBgLight = Color(0xFFEBF3FD);
  static const Color infoBgDark = Color(0xFF152844);

  static const LinearGradient liquidGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      liquidDeepCobalt,
      secondaryNavy,
      liquidBrightCyan,
    ],
    stops: [0.0, 0.55, 1.0],
  );
}
