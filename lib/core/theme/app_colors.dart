import 'package:flutter/material.dart';

/// Brand palette inspired by Areesh olive groves: deep olive leaves,
/// golden pressed oil, sandy Sinai earth and Mediterranean sky.
abstract final class AppColors {
  // Brand
  static const olive = Color(0xFF55692B);
  static const oliveDark = Color(0xFF2F3B16);
  static const oliveLight = Color(0xFF8FA65A);
  static const gold = Color(0xFFC9A227);
  static const goldLight = Color(0xFFE8CF7A);
  static const sand = Color(0xFFF6F1E4);
  static const sandDark = Color(0xFFE9DFC6);
  static const sea = Color(0xFF2E6F8E);
  static const terracotta = Color(0xFFB5562F);

  // Neutrals (light)
  static const ink = Color(0xFF1F2414);
  static const inkMuted = Color(0xFF5E644F);
  static const surfaceLight = Color(0xFFFFFDF7);

  // Dark mode
  static const night = Color(0xFF141A0B);
  static const nightSurface = Color(0xFF1E2612);
  static const nightCard = Color(0xFF283219);

  static const success = Color(0xFF3E8E41);
  static const error = Color(0xFFB3261E);

  static const goldGradient = LinearGradient(
    colors: [gold, goldLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const oliveGradient = LinearGradient(
    colors: [oliveDark, olive],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
