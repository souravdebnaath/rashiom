import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';
import 'panjika_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return lightForLanguage('en');
  }

  static ThemeData lightForLanguage(String language) {
    AppTextStyles.fontFamily = AppLocalizations.fontFamilyFor(language);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: PanjikaColors.pageBg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        tertiary: AppColors.accent,
        surface: AppColors.surfaceLight,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSurface: AppColors.onSurface,
      ),
      textTheme: TextTheme(
        headlineLarge: AppTextStyles.heading1(),
        headlineMedium: AppTextStyles.heading2(),
        headlineSmall: AppTextStyles.heading3(),
        bodyLarge: AppTextStyles.body(),
        bodyMedium: AppTextStyles.bodySmall(),
        bodySmall: AppTextStyles.caption(),
        labelLarge: AppTextStyles.button(),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.body(
          color: AppColors.ink,
        ).copyWith(fontWeight: FontWeight.w600),
        iconTheme: const IconThemeData(color: AppColors.ink),
      ),
      cardTheme: CardThemeData(
        color: AppColors.creamCard,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.saffron,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: AppTextStyles.button(color: AppColors.onPrimary),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold,
          side: const BorderSide(color: AppColors.gold, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: AppTextStyles.button(color: AppColors.gold),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.creamCard,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.mutedInk,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData get dark {
    return darkForLanguage('en');
  }

  static ThemeData darkForLanguage(String language) {
    AppTextStyles.fontFamily = AppLocalizations.fontFamilyFor(language);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkPrimary,
        secondary: AppColors.secondary,
        tertiary: AppColors.darkAccent,
        surface: AppColors.darkSurface,
        error: AppColors.error,
        onSurface: AppColors.darkOnSurface,
      ),
      textTheme: TextTheme(
        headlineLarge: AppTextStyles.heading1(
          color: AppColors.darkOnBackground,
        ),
        headlineMedium: AppTextStyles.heading2(
          color: AppColors.darkOnBackground,
        ),
        headlineSmall: AppTextStyles.heading3(
          color: AppColors.darkOnBackground,
        ),
        bodyLarge: AppTextStyles.body(color: AppColors.darkOnSurface),
        bodyMedium: AppTextStyles.bodySmall(color: AppColors.darkSubtitle),
        bodySmall: AppTextStyles.caption(color: AppColors.darkSubtitle),
        labelLarge: AppTextStyles.button(),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.body(
          color: AppColors.darkOnBackground,
        ).copyWith(fontWeight: FontWeight.w600),
        iconTheme: const IconThemeData(color: AppColors.darkOnBackground),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.saffron,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: AppTextStyles.button(color: AppColors.onPrimary),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold,
          side: const BorderSide(color: AppColors.gold, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: AppTextStyles.button(color: AppColors.gold),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedItemColor: AppColors.darkPrimary,
        unselectedItemColor: AppColors.darkSubtitle,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
