import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tokens chromatiques de la charte graphique officielle — Elokent
/// (`docs/CHARTE_GRAPHIQUE.md` — identité Élo / Fredoka & Nunito / Bleu azur).
abstract final class ElokentColors {
  // Mode clair (défaut — apprentissage quotidien)
  static const Color lightBrand = Color(0xFF1679D5);
  static const Color lightBrandStrong = Color(0xFF0752A4);
  static const Color lightBrandStrongShadow = Color(0xFF043975);
  static const Color lightBrandSoft = Color(0xFFE1F2FF);
  static const Color lightAccent = Color(0xFFFF9855);
  static const Color lightBackground = Color(0xFFF6FAFD);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF172B40);
  static const Color lightTextSecondary = Color(0xFF536779);
  static const Color lightBorder = Color(0xFFD8E5EF);
  static const Color lightSuccess = Color(0xFF16835F);
  static const Color lightWarning = Color(0xFFA65B0B);
  static const Color lightError = Color(0xFFB83442);

  // Mode sombre (concentration & téléprompteur)
  static const Color darkBrand = Color(0xFF64B5FF);
  static const Color darkBrandStrong = Color(0xFF1679D5);
  static const Color darkBrandStrongShadow = Color(0xFF0B4E8F);
  static const Color darkBrandSoft = Color(0xFF203D58);
  static const Color darkAccent = Color(0xFFFF9855);
  static const Color darkBackground = Color(0xFF111F2D);
  static const Color darkSurface = Color(0xFF1B2B3C);
  static const Color darkText = Color(0xFFF4F8FF);
  static const Color darkTextSecondary = Color(0xFFB6C6D8);
  static const Color darkBorder = Color(0xFF354B61);
  static const Color darkSuccess = Color(0xFF62D5A7);
  static const Color darkWarning = Color(0xFFFFB86D);
  static const Color darkError = Color(0xFFFF8E98);
}

/// Extension de thème exposant les tokens sémantiques officiels d'Elokent.
@immutable
class ElokentPalette extends ThemeExtension<ElokentPalette> {
  const ElokentPalette({
    required this.brand,
    required this.brandStrong,
    required this.brandStrongShadow,
    required this.brandSoft,
    required this.accent,
    required this.background,
    required this.surface,
    required this.text,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
  });

  final Color brand;
  final Color brandStrong;
  final Color brandStrongShadow;
  final Color brandSoft;
  final Color accent;
  final Color background;
  final Color surface;
  final Color text;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;

  // Les couleurs de fond pastel ont besoin d’un premier plan plus sombre.
  Color get readingBrand => background.computeLuminance() > 0.5 ? brandStrong : brand;
  Color readingInk(Color tone) => Color.lerp(tone, text,
      background.computeLuminance() > 0.5 ? 0.48 : 0.15)!;

  static const light = ElokentPalette(
    brand: ElokentColors.lightBrand,
    brandStrong: ElokentColors.lightBrandStrong,
    brandStrongShadow: ElokentColors.lightBrandStrongShadow,
    brandSoft: ElokentColors.lightBrandSoft,
    accent: ElokentColors.lightAccent,
    background: ElokentColors.lightBackground,
    surface: ElokentColors.lightSurface,
    text: ElokentColors.lightText,
    textSecondary: ElokentColors.lightTextSecondary,
    border: ElokentColors.lightBorder,
    success: ElokentColors.lightSuccess,
    warning: ElokentColors.lightWarning,
    error: ElokentColors.lightError,
  );

  static const dark = ElokentPalette(
    brand: ElokentColors.darkBrand,
    brandStrong: ElokentColors.darkBrandStrong,
    brandStrongShadow: ElokentColors.darkBrandStrongShadow,
    brandSoft: ElokentColors.darkBrandSoft,
    accent: ElokentColors.darkAccent,
    background: ElokentColors.darkBackground,
    surface: ElokentColors.darkSurface,
    text: ElokentColors.darkText,
    textSecondary: ElokentColors.darkTextSecondary,
    border: ElokentColors.darkBorder,
    success: ElokentColors.darkSuccess,
    warning: ElokentColors.darkWarning,
    error: ElokentColors.darkError,
  );

  @override
  ElokentPalette copyWith({
    Color? brand,
    Color? brandStrong,
    Color? brandStrongShadow,
    Color? brandSoft,
    Color? accent,
    Color? background,
    Color? surface,
    Color? text,
    Color? textSecondary,
    Color? border,
    Color? success,
    Color? warning,
    Color? error,
  }) {
    return ElokentPalette(
      brand: brand ?? this.brand,
      brandStrong: brandStrong ?? this.brandStrong,
      brandStrongShadow: brandStrongShadow ?? this.brandStrongShadow,
      brandSoft: brandSoft ?? this.brandSoft,
      accent: accent ?? this.accent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
    );
  }

  @override
  ElokentPalette lerp(ThemeExtension<ElokentPalette>? other, double t) {
    if (other is! ElokentPalette) return this;
    return ElokentPalette(
      brand: Color.lerp(brand, other.brand, t)!,
      brandStrong: Color.lerp(brandStrong, other.brandStrong, t)!,
      brandStrongShadow:
          Color.lerp(brandStrongShadow, other.brandStrongShadow, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      text: Color.lerp(text, other.text, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}

extension ElokentPaletteContext on BuildContext {
  ElokentPalette get elokentColors =>
      Theme.of(this).extension<ElokentPalette>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? ElokentPalette.dark
          : ElokentPalette.light);
}

abstract final class ElokentTheme {
  static const String displayFontFamily = 'Fredoka';
  static const String bodyFontFamily = 'Nunito';

  static TextTheme _buildTextTheme(ElokentPalette palette) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 40,
        height: 44 / 40,
        fontWeight: FontWeight.w700,
        color: palette.text,
      ),
      headlineLarge: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 32,
        height: 36 / 32,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      headlineMedium: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 24,
        height: 29 / 24,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      headlineSmall: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 20,
        height: 25 / 20,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      titleLarge: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 20,
        height: 25 / 20,
        fontWeight: FontWeight.w600,
        color: palette.text,
      ),
      titleMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w700,
        color: palette.text,
      ),
      titleSmall: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w700,
        color: palette.text,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w500,
        color: palette.text,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w500,
        color: palette.text,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        color: palette.textSecondary,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 16,
        height: 20 / 16,
        fontWeight: FontWeight.w800,
        color: palette.text,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w700,
        color: palette.textSecondary,
      ),
      labelSmall: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        color: palette.textSecondary,
      ),
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ElokentPalette palette,
  }) {
    final isDark = brightness == Brightness.dark;
    final textTheme = _buildTextTheme(palette);

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.brandStrong,
      onPrimary: Colors.white,
      primaryContainer: palette.brandSoft,
      onPrimaryContainer: palette.text,
      secondary: palette.brand,
      onSecondary: isDark ? palette.background : Colors.white,
      secondaryContainer: palette.brandSoft,
      onSecondaryContainer: palette.text,
      tertiary: palette.accent,
      onTertiary: ElokentColors.lightText,
      error: palette.error,
      onError: isDark ? palette.background : Colors.white,
      surface: palette.surface,
      onSurface: palette.text,
      surfaceContainerHighest: palette.brandSoft,
      onSurfaceVariant: palette.textSecondary,
      outline: palette.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: bodyFontFamily,
      scaffoldBackgroundColor: palette.background,
      colorScheme: colorScheme,
      textTheme: textTheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        toolbarHeight: 60,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: palette.surface,
                systemNavigationBarIconBrightness: Brightness.light,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: palette.surface,
                systemNavigationBarIconBrightness: Brightness.dark,
              ),
        titleTextStyle: textTheme.headlineMedium,
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: palette.border.withValues(alpha: isDark ? 0.7 : 0.9),
            width: 1,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.brandStrong,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.brandStrong,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: textTheme.labelLarge,
          side: BorderSide(color: palette.brandStrong, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.brandStrong,
          minimumSize: const Size(48, 48),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.brandSoft,
        side: BorderSide(color: palette.border),
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelSmall?.copyWith(color: palette.text),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        elevation: 0,
        indicatorColor: palette.brandSoft,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected
                ? (isDark ? palette.brand : palette.brandStrong)
                : palette.textSecondary,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: bodyFontFamily,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected
                ? (isDark ? palette.brand : palette.brandStrong)
                : palette.textSecondary,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: isDark ? palette.brand : palette.brandStrong,
        unselectedLabelColor: palette.textSecondary,
        indicatorColor: isDark ? palette.brand : palette.brandStrong,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: palette.border.withValues(alpha: 0.65),
        labelStyle: textTheme.titleSmall,
        unselectedLabelStyle: textTheme.bodySmall,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: isDark ? palette.brand : palette.brandStrong,
        inactiveTrackColor: palette.border,
        thumbColor: isDark ? palette.brand : palette.brandStrong,
      ),
    );
  }

  static ThemeData light() => _buildTheme(
        brightness: Brightness.light,
        palette: ElokentPalette.light,
      );

  static ThemeData dark() => _buildTheme(
        brightness: Brightness.dark,
        palette: ElokentPalette.dark,
      );
}
