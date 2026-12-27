import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ─── Locked palette ───
  static const Color cream = Color(0xFFFBEFEF);
  static const Color blush = Color(0xFFFFE2E2);
  static const Color dustyRose = Color(0xFFF5CBCB);
  static const Color lavender = Color(0xFFC5B3D3);

  // ─── Derived ───
  static const Color ink = Color(0xFF2E2233);
  static const Color inkSoft = Color(0xFF5C4D66);
  static const Color mutedError = Color(0xFF8B4060);
  static const Color mutedErrorBg = Color(0xFFF5E0E6);

  // ─── Aliases ───
  static const Color primary = lavender;
  static const Color background = cream;
  static const Color surface = blush;
  static const Color surfaceActive = dustyRose;

  // ─── Text ───
  static const Color textPrimary = ink;
  static const Color textSecondary = inkSoft;
  static const Color textTertiary = Color(0xFF9B8FA3);
  static const Color textOnPrimary = Colors.white;

  // ─── Semantic ───
  static const Color error = mutedError;
  static const Color errorBg = mutedErrorBg;
  static const Color success = Color(0xFF6B8F71);

  // ─── Dark theme ───
  static const Color darkBg = Color(0xFF1A1520);
  static const Color darkSurface = Color(0xFF241E2C);
  static const Color darkSurfaceVariant = Color(0xFF2E2838);
  static const Color darkTextPrimary = Color(0xFFF0E8F2);
  static const Color darkTextSecondary = Color(0xFFA89BB3);
}

class AppTheme {
  AppTheme._();

  // Bundled font families (declared under `fonts:` in pubspec.yaml).
  // No network fetching at runtime.
  static TextStyle _serif({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'Playfair Display',
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static TextStyle _sans({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'Inter',
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  // ───── Light Theme ─────

  static final ThemeData lightTheme = _buildLightTheme();

  static ThemeData _buildLightTheme() {
    final serifText = _serif();
    final sansText = _sans();

    final textTheme = TextTheme(
      displayLarge: serifText.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        letterSpacing: -0.5,
        height: 1.15,
      ),
      displayMedium: serifText.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        letterSpacing: -0.3,
        height: 1.2,
      ),
      displaySmall: serifText.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        height: 1.25,
      ),
      headlineMedium: serifText.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        height: 1.3,
      ),
      headlineSmall: serifText.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
      titleLarge: sansText.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
      titleMedium: sansText.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        letterSpacing: 0.1,
      ),
      titleSmall: sansText.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
        letterSpacing: 0.5,
      ),
      bodyLarge: sansText.copyWith(
        fontSize: 16,
        color: AppColors.ink,
        height: 1.5,
      ),
      bodyMedium: sansText.copyWith(
        fontSize: 14,
        color: AppColors.textSecondary,
        height: 1.5,
      ),
      bodySmall: sansText.copyWith(
        fontSize: 12,
        color: AppColors.textTertiary,
        height: 1.4,
      ),
      labelLarge: sansText.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: 0.3,
      ),
      labelMedium: sansText.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.textTertiary,
        letterSpacing: 1.2,
      ),
      labelSmall: sansText.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: AppColors.textTertiary,
        letterSpacing: 1.0,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: textTheme,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.lavender,
        onPrimary: Colors.white,
        secondary: AppColors.dustyRose,
        onSecondary: AppColors.ink,
        surface: AppColors.blush,
        onSurface: AppColors.ink,
        error: AppColors.mutedError,
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: _sans(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.ink,
          letterSpacing: 0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.blush,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: AppColors.dustyRose,
            width: 0.5,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lavender,
          foregroundColor: Colors.white,
          elevation: 0,
          disabledBackgroundColor: AppColors.lavender.withValues(alpha: 0.5),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: _sans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.lavender,
          side: const BorderSide(color: AppColors.lavender, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: _sans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.lavender,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.lavender,
          textStyle: _sans(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cream,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.dustyRose),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.dustyRose),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lavender, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.mutedError),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: _sans(
          color: AppColors.textTertiary,
          fontSize: 14,
        ),
        labelStyle: _sans(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: _sans(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.dustyRose,
        thickness: 0.5,
        space: 0.5,
      ),
    );
  }

  // ───── Dark Theme ─────

  static final ThemeData darkTheme = _buildDarkTheme();

  static ThemeData _buildDarkTheme() {
    final serifText = _serif();
    final sansText = _sans();

    final textTheme = TextTheme(
      displayLarge: serifText.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: AppColors.darkTextPrimary,
        letterSpacing: -0.5,
        height: 1.15,
      ),
      displayMedium: serifText.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: AppColors.darkTextPrimary,
        letterSpacing: -0.3,
      ),
      displaySmall: serifText.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.darkTextPrimary,
      ),
      headlineMedium: serifText.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.darkTextPrimary,
      ),
      headlineSmall: serifText.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: AppColors.darkTextPrimary,
      ),
      titleLarge: sansText.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.darkTextPrimary,
      ),
      titleMedium: sansText.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.darkTextPrimary,
      ),
      titleSmall: sansText.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.darkTextPrimary,
        letterSpacing: 0.5,
      ),
      bodyLarge: sansText.copyWith(
        fontSize: 16,
        color: AppColors.darkTextPrimary,
        height: 1.5,
      ),
      bodyMedium: sansText.copyWith(
        fontSize: 14,
        color: AppColors.darkTextSecondary,
        height: 1.5,
      ),
      bodySmall: sansText.copyWith(
        fontSize: 12,
        color: AppColors.darkTextSecondary.withValues(alpha: 0.7),
      ),
      labelLarge: sansText.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.darkTextPrimary,
      ),
      labelMedium: sansText.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.darkTextSecondary,
        letterSpacing: 1.2,
      ),
      labelSmall: sansText.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: AppColors.darkTextSecondary.withValues(alpha: 0.7),
        letterSpacing: 1.0,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      textTheme: textTheme,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: AppColors.lavender,
        onPrimary: AppColors.ink,
        secondary: AppColors.dustyRose,
        onSecondary: AppColors.ink,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkTextPrimary,
        error: Color(0xFFD48A9E),
        onError: AppColors.ink,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBg,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: _sans(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.darkTextPrimary,
          letterSpacing: 0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: AppColors.dustyRose.withValues(alpha: 0.15),
            width: 0.5,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lavender,
          foregroundColor: AppColors.ink,
          elevation: 0,
          disabledBackgroundColor: AppColors.lavender.withValues(alpha: 0.4),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: _sans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.lavender,
          side: BorderSide(color: AppColors.lavender.withValues(alpha: 0.5)),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.lavender,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.dustyRose.withValues(alpha: 0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.dustyRose.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lavender, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD48A9E)),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: _sans(
          color: AppColors.darkTextSecondary.withValues(alpha: 0.5),
          fontSize: 14,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkSurfaceVariant,
        contentTextStyle: _sans(color: AppColors.darkTextPrimary, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.dustyRose.withValues(alpha: 0.15),
        thickness: 0.5,
        space: 0.5,
      ),
    );
  }
}
