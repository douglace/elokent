import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palette « Scène & Édition » définie dans le Cahier des Charges.
abstract final class ElokentColors {
  // Mode sombre (par défaut — confort de lecture au téléprompteur)
  static const Color darkBackground = Color(0xFF0F1115);
  static const Color darkSurface = Color(0xFF171A21);
  static const Color darkBorder = Color(0xFF262B36);
  static const Color darkTextPrimary = Color(0xFFF3EFE6);
  static const Color darkTextSecondary = Color(0xFF9DA5B4);
  static const Color darkAccentGold = Color(0xFFD4A853);
  static const Color darkAccentBreath = Color(0xFF6FA3B8);
  static const Color darkSuccessSage = Color(0xFF6BA37A);

  // Mode clair (papier crème — optionnel)
  static const Color lightBackground = Color(0xFFFAF7F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE6E0D4);
  static const Color lightTextPrimary = Color(0xFF1C1F26);
  static const Color lightTextSecondary = Color(0xFF5C6270);
  static const Color lightAccentGold = Color(0xFFA87B28);
  static const Color lightAccentBreath = Color(0xFF3D738A);
  static const Color lightSuccessSage = Color(0xFF3E7A50);
}

abstract final class ElokentTheme {
  static ThemeData dark() {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    ).apply(
      bodyColor: ElokentColors.darkTextPrimary,
      displayColor: ElokentColors.darkTextPrimary,
    );

    final editorialDisplay = GoogleFonts.newsreader(
      color: ElokentColors.darkTextPrimary,
      fontWeight: FontWeight.w500,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ElokentColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: ElokentColors.darkAccentGold,
        onPrimary: ElokentColors.darkBackground,
        secondary: ElokentColors.darkAccentBreath,
        onSecondary: ElokentColors.darkBackground,
        tertiary: ElokentColors.darkSuccessSage,
        surface: ElokentColors.darkSurface,
        onSurface: ElokentColors.darkTextPrimary,
        outline: ElokentColors.darkBorder,
      ),
      textTheme: baseTextTheme.copyWith(
        displaySmall: editorialDisplay.copyWith(fontSize: 32, height: 1.2),
        headlineMedium: editorialDisplay.copyWith(fontSize: 26, height: 1.25),
        headlineSmall: editorialDisplay.copyWith(fontSize: 22, height: 1.3),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: ElokentColors.darkTextPrimary,
        ),
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          color: ElokentColors.darkTextSecondary,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: ElokentColors.darkBackground,
        foregroundColor: ElokentColors.darkTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: ElokentColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: ElokentColors.darkBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ElokentColors.darkSurface,
        indicatorColor: ElokentColors.darkAccentGold.withValues(alpha: 0.16),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? ElokentColors.darkAccentGold
                : ElokentColors.darkTextSecondary,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? ElokentColors.darkAccentGold
                : ElokentColors.darkTextSecondary,
          );
        }),
      ),
    );
  }

  static ThemeData light() {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.light().textTheme,
    ).apply(
      bodyColor: ElokentColors.lightTextPrimary,
      displayColor: ElokentColors.lightTextPrimary,
    );

    final editorialDisplay = GoogleFonts.newsreader(
      color: ElokentColors.lightTextPrimary,
      fontWeight: FontWeight.w500,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: ElokentColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: ElokentColors.lightAccentGold,
        onPrimary: Colors.white,
        secondary: ElokentColors.lightAccentBreath,
        onSecondary: Colors.white,
        tertiary: ElokentColors.lightSuccessSage,
        surface: ElokentColors.lightSurface,
        onSurface: ElokentColors.lightTextPrimary,
        outline: ElokentColors.lightBorder,
      ),
      textTheme: baseTextTheme.copyWith(
        displaySmall: editorialDisplay.copyWith(fontSize: 32, height: 1.2),
        headlineMedium: editorialDisplay.copyWith(fontSize: 26, height: 1.25),
        headlineSmall: editorialDisplay.copyWith(fontSize: 22, height: 1.3),
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          color: ElokentColors.lightTextSecondary,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: ElokentColors.lightBackground,
        foregroundColor: ElokentColors.lightTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: ElokentColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: ElokentColors.lightBorder),
        ),
      ),
    );
  }
}
