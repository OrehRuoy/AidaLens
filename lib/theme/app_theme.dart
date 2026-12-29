import 'package:flutter/material.dart';

/// "Warm Linen & Thread" visual design system.
class AppColors {
  AppColors._();

  // Light — Warm Linen & Thread
  static const Color linenSurface = Color(0xFFFAF6F0);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color linenBorder = Color(0xFFE8DFD3);
  static const Color sage = Color(0xFF2E5E4E);
  static const Color sageSoft = Color(0xFFE9F1EE);
  static const Color terracotta = Color(0xFFC45C3E);
  static const Color terracottaSoft = Color(0xFFFAEEEA);
  static const Color charcoal = Color(0xFF23201D);
  static const Color mutedTaupe = Color(0xFF6B6258);
  static const Color goldThread = Color(0xFFC6923A);

  // Warm Low-Glare Night Mode (no harsh pure black)
  static const Color nightSurface = Color(0xFF1E1C1A);
  static const Color nightCard = Color(0xFF292623);
  static const Color nightBorder = Color(0xFF3C3630);
  static const Color nightSage = Color(0xFF6EA994);
  static const Color nightSageSoft = Color(0xFF25352F);
  static const Color nightTerracotta = Color(0xFFE28264);
  static const Color nightTerracottaSoft = Color(0xFF3B2822);
  static const Color nightCream = Color(0xFFF3EDE4);
  static const Color nightMuted = Color(0xFFB3A99D);
}

class AppTheme {
  AppTheme._();

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 680;

  static TextStyle tabular(TextStyle base) =>
      base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.sage,
      onPrimary: Colors.white,
      primaryContainer: AppColors.sageSoft,
      onPrimaryContainer: AppColors.sage,
      secondary: AppColors.terracotta,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.terracottaSoft,
      onSecondaryContainer: AppColors.terracotta,
      surface: AppColors.linenSurface,
      onSurface: AppColors.charcoal,
      surfaceContainerHighest: AppColors.cardSurface,
      onSurfaceVariant: AppColors.mutedTaupe,
      outline: AppColors.linenBorder,
      outlineVariant: AppColors.linenBorder,
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBg: AppColors.linenSurface,
      cardBg: AppColors.cardSurface,
      border: AppColors.linenBorder,
      ink: AppColors.charcoal,
      muted: AppColors.mutedTaupe,
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.nightSage,
      onPrimary: Color(0xFF13221D),
      primaryContainer: AppColors.nightSageSoft,
      onPrimaryContainer: AppColors.nightSage,
      secondary: AppColors.nightTerracotta,
      onSecondary: Color(0xFF26120B),
      secondaryContainer: AppColors.nightTerracottaSoft,
      onSecondaryContainer: AppColors.nightTerracotta,
      surface: AppColors.nightSurface,
      onSurface: AppColors.nightCream,
      surfaceContainerHighest: AppColors.nightCard,
      onSurfaceVariant: AppColors.nightMuted,
      outline: AppColors.nightBorder,
      outlineVariant: AppColors.nightBorder,
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBg: AppColors.nightSurface,
      cardBg: AppColors.nightCard,
      border: AppColors.nightBorder,
      ink: AppColors.nightCream,
      muted: AppColors.nightMuted,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color scaffoldBg,
    required Color cardBg,
    required Color border,
    required Color ink,
    required Color muted,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: base.textTheme.titleLarge!.merge(
          TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: ink,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: base.textTheme.labelLarge!.merge(
            TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: border, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: base.textTheme.labelLarge!.merge(
            TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: border,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.14),
        trackHeight: 4.5,
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      textTheme: base.textTheme.copyWith(
        headlineMedium: base.textTheme.headlineMedium!.merge(
          TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            height: 1.18,
            color: ink,
          ),
        ),
        headlineSmall: base.textTheme.headlineSmall!.merge(
          TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            height: 1.22,
            color: ink,
          ),
        ),
        titleLarge: base.textTheme.titleLarge!.merge(
          TextStyle(
            fontSize: 17.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.15,
            color: ink,
          ),
        ),
        titleMedium: base.textTheme.titleMedium!.merge(
          TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: ink),
        ),
        bodyLarge: base.textTheme.bodyLarge!.merge(
          TextStyle(fontSize: 15, height: 1.4, color: ink),
        ),
        bodyMedium: base.textTheme.bodyMedium!.merge(
          TextStyle(fontSize: 13.5, height: 1.4, color: muted),
        ),
        labelLarge: base.textTheme.labelLarge!.merge(
          TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: ink),
        ),
      ),
    );
  }
}
