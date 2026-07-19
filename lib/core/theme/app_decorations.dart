import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppDecorations {
  AppDecorations._();

  static BoxDecoration glassCard({bool isDark = false}) {
    return BoxDecoration(
      color:
          (isDark ? AppColors.darkGlassBackground : AppColors.glassBackground)
              .withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
        color: AppColors.gold.withValues(alpha: 0.42),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.gold.withValues(alpha: 0.12),
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.34),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  static BoxDecoration solidCard({bool isDark = false}) {
    return BoxDecoration(
      color: isDark ? AppColors.darkSurface : AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.28),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  static BoxDecoration gradientCard({bool isDark = false}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [AppColors.purpleDeep, AppColors.purpleMid, AppColors.purpleGlow]
            : [AppColors.purpleDeep, AppColors.purpleMid, AppColors.purpleGlow],
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.gold.withValues(alpha: 0.14),
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
      ],
    );
  }

  static BoxDecoration luckyChip({bool isDark = false}) {
    return BoxDecoration(
      color:
          (isDark ? AppColors.darkGlassBackground : AppColors.glassBackground)
              .withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.glassBorder, width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static BoxDecoration premiumGradient() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.purpleDeep,
          AppColors.primary.withValues(alpha: 0.9),
        ],
      ),
      border: Border.all(color: AppColors.border),
      boxShadow: [
        BoxShadow(
          color: AppColors.gold.withValues(alpha: 0.18),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  static InputDecoration textFieldDecoration({
    required String hint,
    bool isDark = false,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: isDark ? AppColors.darkSubtitle : AppColors.subtitle,
        fontSize: 14,
      ),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: isDark ? AppColors.darkSurface : AppColors.surfaceLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }

  static RoundedRectangleBorder cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );

  static RoundedRectangleBorder chipShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  );

  static RoundedRectangleBorder buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(18),
  );

  static const double cardPadding = 16.0;
  static const double cardGap = 12.0;
  static const double screenPadding = 16.0;
}
