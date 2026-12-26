import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static const sans = 'Inter';
  static const display = 'PlusJakartaSans';

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: sans,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.navy,
        primary: AppColors.navy,
        secondary: AppColors.copper,
        surface: AppColors.paper,
        error: AppColors.danger,
      ),
    );
    return _apply(base, dark: false);
  }

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: sans,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.copper,
        brightness: Brightness.dark,
        primary: AppColors.copper,
        secondary: AppColors.sage,
        surface: AppColors.darkBg,
        error: AppColors.danger,
      ),
    );
    return _apply(base, dark: true);
  }

  static ThemeData _apply(ThemeData base, {required bool dark}) {
    final ink = dark ? Colors.white : AppColors.ink;
    final muted = dark ? Colors.white70 : AppColors.muted;
    final textTheme = _textTheme(base.textTheme, ink: ink, muted: muted);

    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      scaffoldBackgroundColor: dark ? AppColors.darkBg : AppColors.paper,
      iconTheme: IconThemeData(
        color: dark ? Colors.white70 : AppColors.navy,
        size: 22,
        fill: 0,
        weight: 400,
        opticalSize: 24,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: ink,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: dark ? AppColors.darkCard : AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: dark ? AppColors.darkLine : AppColors.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? AppColors.darkCard : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: dark ? AppColors.darkLine : AppColors.line,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: dark ? AppColors.darkLine : AppColors.line,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.copper, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: dark ? Colors.white : AppColors.navy,
          side: BorderSide(color: dark ? AppColors.darkLine : AppColors.line),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: dark ? Colors.white : AppColors.navy,
          backgroundColor:
              dark
                  ? AppColors.darkLine
                  : AppColors.navy.withValues(alpha: 0.08),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: textTheme.labelLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
        indicatorColor:
            dark
                ? AppColors.copper.withValues(alpha: 0.22)
                : AppColors.navy.withValues(alpha: 0.10),
        backgroundColor: dark ? AppColors.darkCard : Colors.white,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 10,
        backgroundColor: dark ? const Color(0xFF1C2740) : AppColors.navy,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark ? AppColors.darkCard : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrimColor: Colors.black.withValues(alpha: 0.38),
        shape: const RoundedRectangleBorder(),
      ),
      dividerColor: dark ? AppColors.darkLine : AppColors.line,
    );
  }

  static TextTheme _textTheme(
    TextTheme base, {
    required Color ink,
    required Color muted,
  }) {
    TextStyle displayStyle(
      TextStyle? style, {
      double? size,
      FontWeight weight = FontWeight.w600,
    }) {
      return (style ?? const TextStyle()).copyWith(
        fontFamily: display,
        fontFamilyFallback: const [sans],
        fontWeight: weight,
        fontSize: size ?? style?.fontSize,
        color: ink,
        height: 1.2,
      );
    }

    TextStyle sansStyle(
      TextStyle? style, {
      double? size,
      FontWeight weight = FontWeight.w400,
      Color? color,
      List<FontFeature>? features,
    }) {
      return (style ?? const TextStyle()).copyWith(
        fontFamily: sans,
        fontWeight: weight,
        fontSize: size ?? style?.fontSize,
        color: color ?? ink,
        fontFeatures: features,
      );
    }

    return base.copyWith(
      displayLarge: displayStyle(base.displayLarge, size: 48),
      displayMedium: displayStyle(base.displayMedium, size: 40),
      displaySmall: displayStyle(base.displaySmall, size: 32),
      headlineLarge: displayStyle(base.headlineLarge, size: 28),
      headlineMedium: displayStyle(base.headlineMedium, size: 24),
      headlineSmall: displayStyle(
        base.headlineSmall,
        size: 22,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      titleLarge: displayStyle(base.titleLarge, size: 20),
      titleMedium: sansStyle(
        base.titleMedium,
        size: 16,
        weight: FontWeight.w600,
      ),
      titleSmall: sansStyle(base.titleSmall, size: 14, weight: FontWeight.w600),
      bodyLarge: sansStyle(base.bodyLarge, size: 16),
      bodyMedium: sansStyle(base.bodyMedium, size: 14),
      bodySmall: sansStyle(base.bodySmall, size: 12, color: muted),
      labelLarge: sansStyle(base.labelLarge, size: 14, weight: FontWeight.w600),
      labelMedium: sansStyle(
        base.labelMedium,
        size: 12,
        weight: FontWeight.w600,
      ),
      labelSmall: sansStyle(
        base.labelSmall,
        size: 11,
        weight: FontWeight.w600,
        color: muted,
      ),
    );
  }
}
