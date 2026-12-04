import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData light(Locale locale) => _build(
        locale,
        ColorScheme.fromSeed(
          seedColor: AppColors.olive,
          brightness: Brightness.light,
          primary: AppColors.olive,
          onPrimary: Colors.white,
          secondary: AppColors.gold,
          onSecondary: AppColors.ink,
          tertiary: AppColors.sea,
          surface: AppColors.surfaceLight,
          onSurface: AppColors.ink,
          error: AppColors.error,
        ),
        AppColors.sand,
      );

  static ThemeData dark(Locale locale) => _build(
        locale,
        ColorScheme.fromSeed(
          seedColor: AppColors.olive,
          brightness: Brightness.dark,
          primary: AppColors.oliveLight,
          onPrimary: AppColors.night,
          secondary: AppColors.goldLight,
          onSecondary: AppColors.night,
          tertiary: const Color(0xFF7DB7D3),
          surface: AppColors.nightSurface,
          onSurface: const Color(0xFFEFEBDD),
        ),
        AppColors.night,
      );

  static ThemeData _build(Locale locale, ColorScheme scheme, Color scaffold) {
    final isArabic = locale.languageCode == 'ar';
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final bodyTheme = isArabic
        ? GoogleFonts.cairoTextTheme(base.textTheme)
        : GoogleFonts.interTextTheme(base.textTheme);
    final displayFont = isArabic
        ? GoogleFonts.cairo(fontWeight: FontWeight.w800)
        : GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700);

    TextStyle? display(TextStyle? s) =>
        s?.merge(displayFont).copyWith(color: scheme.onSurface);

    final textTheme = bodyTheme
        .copyWith(
          displayLarge: display(bodyTheme.displayLarge),
          displayMedium: display(bodyTheme.displayMedium),
          displaySmall: display(bodyTheme.displaySmall),
          headlineLarge: display(bodyTheme.headlineLarge),
          headlineMedium: display(bodyTheme.headlineMedium),
          headlineSmall: display(bodyTheme.headlineSmall),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final radius = BorderRadius.circular(16);

    return base.copyWith(
      scaffoldBackgroundColor: scaffold,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .4)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: radius),
          side: BorderSide(color: scheme.primary),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: radius),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondary.withValues(alpha: .35),
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondary.withValues(alpha: .35),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
