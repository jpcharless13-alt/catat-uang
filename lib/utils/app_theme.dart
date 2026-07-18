// lib/utils/app_theme.dart
// Coffee Theme Design System — Catat Uang v2
// Typography: Sora (headlines), Hanken Grotesk (body), JetBrains Mono (data)

import 'package:flutter/material.dart';

class AppTokens {
  AppTokens._();

  // ─── Core Colors (Kopi) ───
  static const Color primary = Color(0xFF6F4E37);           // Espresso Brown
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF8B6F5E);   // Light Espresso
  static const Color onPrimaryContainer = Color(0xFFFFFBF7);
  static const Color primaryFixed = Color(0xFFD4C4B0);
  static const Color primaryFixedDim = Color(0xFF8B6F5E);
  static const Color onPrimaryFixed = Color(0xFF2C1810);
  static const Color onPrimaryFixedVariant = Color(0xFF5C3D2E);
  static const Color inversePrimary = Color(0xFF8B6F5E);

  static const Color secondary = Color(0xFFC4A882);          // Latte
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFE8D5BC);
  static const Color onSecondaryContainer = Color(0xFF5C4A2E);
  static const Color secondaryFixed = Color(0xFFE8D5BC);
  static const Color secondaryFixedDim = Color(0xFFC4A882);
  static const Color onSecondaryFixed = Color(0xFF2C1E10);
  static const Color onSecondaryFixedVariant = Color(0xFF8B7355);

  static const Color tertiary = Color(0xFF7CB342);           // Matcha Green
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFA5D86E);
  static const Color onTertiaryContainer = Color(0xFF1B3700);
  static const Color tertiaryFixed = Color(0xFFC5E8A0);
  static const Color tertiaryFixedDim = Color(0xFF7CB342);
  static const Color onTertiaryFixed = Color(0xFF0E1F00);
  static const Color onTertiaryFixedVariant = Color(0xFF3D6B00);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // ─── Surface & Background (Warm Cream) ───
  static const Color surface = Color(0xFFFFF8F0);            // Warm Cream
  static const Color surfaceDim = Color(0xFFF5EDE3);         // Cream dim
  static const Color surfaceBright = Color(0xFFFFF8F0);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFFAF0E6);
  static const Color surfaceContainer = Color(0xFFF5EDE3);
  static const Color surfaceContainerHigh = Color(0xFFEEE3D5);
  static const Color surfaceContainerHighest = Color(0xFFE6D8C8);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color backgroundFaint = Color(0xFFFFF8F0);
  static const Color surfaceTint = Color(0xFF6F4E37);

  static const Color onSurface = Color(0xFF2C1810);          // Dark espresso
  static const Color onSurfaceVariant = Color(0xFF6F5B4A);   // Medium brown
  static const Color inverseSurface = Color(0xFF3C2A1E);
  static const Color inverseOnSurface = Color(0xFFFFF0E0);
  static const Color background = Color(0xFFFFF8F0);         // Warm Cream
  static const Color onBackground = Color(0xFF2C1810);

  static const Color outline = Color(0xFF8B7B6B);
  static const Color outlineVariant = Color(0xFFD4C4B0);
  static const Color surfaceVariant = Color(0xFFF0E0D0);

  // ─── Status Colors ───
  static const Color statusSafe = Color(0xFF7CB342);         // Matcha (hijau)
  static const Color statusCaution = Color(0xFFF59E0B);      // Kuning
  static const Color statusCritical = Color(0xFFE74C3C);     // Espresso Tumpah (merah)

  // ─── Chart Colors (Nuansa Kopi) ───
  static const Color chartEspresso = Color(0xFF3C1518);      // Expense besar
  static const Color chartAmericano = Color(0xFF69442B);     // Expense sedang
  static const Color chartLatte = Color(0xFFC4A882);         // Expense kecil
  static const Color chartMatcha = Color(0xFF7CB342);        // Income

  // ─── Spacing (logical px, matches 1rem = 16px) ───
  static const double containerMargin = 20.0; // 1.25rem
  static const double stackGap = 16.0; // 1rem
  static const double sectionGap = 32.0; // 2rem
  static const double cardPadding = 24.0; // 1.5rem
  static const double innerElementGap = 8.0; // 0.5rem

  // ─── Border Radius ───
  static const double radiusSm = 4.0;
  static const double radiusDefault = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusFull = 9999.0;

  // ─── Shadow ───
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: const Color(0xFF000000).withAlpha(15), // 6% opacity
      blurRadius: 15,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get navShadow => [
    BoxShadow(
      color: const Color(0xFF000000).withAlpha(15),
      blurRadius: 15,
      offset: const Offset(0, -4),
    ),
  ];
}

/// Text styles using Sora, Hanken Grotesk, JetBrains Mono
/// Fonts loaded via assets or system fallback to sans-serif.
class AppTypography {
  AppTypography._();

  static const String _sora = 'Sora';
  static const String _hanken = 'Hanken Grotesk';
  static const String _jetbrains = 'JetBrains Mono';

  // Display Financial — Sora 700 36px
  static TextStyle get displayFinancial => const TextStyle(
    fontFamily: _sora,
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 44 / 36,
    letterSpacing: -0.02,
  );

  // Display Financial Mobile — Sora 700 28px
  static TextStyle get displayFinancialMobile => const TextStyle(
    fontFamily: _sora,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 36 / 28,
  );

  // Headline Large — Sora 700 24px
  static TextStyle get headlineLg => const TextStyle(
    fontFamily: _sora,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 32 / 24,
  );

  // Headline Medium — Sora 600 20px
  static TextStyle get headlineMd => const TextStyle(
    fontFamily: _sora,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 28 / 20,
  );

  // Body Large — Hanken Grotesk 400 18px
  static TextStyle get bodyLg => const TextStyle(
    fontFamily: _hanken,
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 26 / 18,
  );

  // Body Medium — Hanken Grotesk 400 16px
  static TextStyle get bodyMd => const TextStyle(
    fontFamily: _hanken,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );

  // Label Mono — JetBrains Mono 500 12px
  static TextStyle get labelMono => const TextStyle(
    fontFamily: _jetbrains,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0.05,
  );
}

class AppTheme {
  AppTheme._();

  // ─── Light Theme ───
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppTokens.primary,
        onPrimary: AppTokens.onPrimary,
        primaryContainer: AppTokens.primaryContainer,
        onPrimaryContainer: AppTokens.onPrimaryContainer,
        secondary: AppTokens.secondary,
        onSecondary: AppTokens.onSecondary,
        secondaryContainer: AppTokens.secondaryContainer,
        onSecondaryContainer: AppTokens.onSecondaryContainer,
        tertiary: AppTokens.tertiary,
        onTertiary: AppTokens.onTertiary,
        tertiaryContainer: AppTokens.tertiaryContainer,
        onTertiaryContainer: AppTokens.onTertiaryContainer,
        error: AppTokens.error,
        onError: AppTokens.onError,
        errorContainer: AppTokens.errorContainer,
        onErrorContainer: AppTokens.onErrorContainer,
        surface: AppTokens.surface,
        onSurface: AppTokens.onSurface,
        onSurfaceVariant: AppTokens.onSurfaceVariant,
        outline: AppTokens.outline,
        outlineVariant: AppTokens.outlineVariant,
        surfaceContainerHighest: AppTokens.surfaceContainerHighest,
      ),
      scaffoldBackgroundColor: AppTokens.background,
      textTheme: TextTheme(
        displayLarge: AppTypography.displayFinancial,
        displayMedium: AppTypography.displayFinancialMobile,
        headlineLarge: AppTypography.headlineLg,
        headlineMedium: AppTypography.headlineMd,
        bodyLarge: AppTypography.bodyLg,
        bodyMedium: AppTypography.bodyMd,
        labelSmall: AppTypography.labelMono,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppTokens.surface,
        foregroundColor: AppTokens.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontFamily: 'Sora',
          color: AppTokens.primary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          height: 32 / 24,
        ),
        shadowColor: const Color(0xFF000000).withAlpha(15),
      ),
      cardTheme: CardThemeData(
        color: AppTokens.surfaceWhite,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppTokens.primary,
        foregroundColor: AppTokens.onPrimary,
        elevation: 4,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: const BorderSide(color: AppTokens.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(
          fontFamily: 'Hanken Grotesk',
          color: AppTokens.outlineVariant,
          fontSize: 16,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTokens.primary,
          foregroundColor: AppTokens.onPrimary,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppTokens.surface,
        selectedItemColor: AppTokens.secondary,
        unselectedItemColor: AppTokens.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppTokens.onPrimary,
        unselectedLabelColor: AppTokens.onSurfaceVariant,
        indicatorColor: AppTokens.primary,
        labelStyle: AppTypography.labelMono,
        unselectedLabelStyle: AppTypography.labelMono,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppTokens.inverseSurface,
        contentTextStyle: const TextStyle(
          fontFamily: 'Hanken Grotesk',
          color: AppTokens.inverseOnSurface,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(
        color: AppTokens.surfaceVariant,
        thickness: 1,
        space: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppTokens.surfaceContainerHigh,
        selectedColor: AppTokens.primary,
        labelStyle: AppTypography.labelMono,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
        ),
      ),
    );
  }

  // ─── Dark Theme ───
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppTokens.primaryFixedDim,
        onPrimary: AppTokens.onPrimaryFixed,
        primaryContainer: AppTokens.primary,
        onPrimaryContainer: AppTokens.onPrimaryContainer,
        secondary: AppTokens.secondaryFixedDim,
        onSecondary: AppTokens.onSecondaryFixed,
        secondaryContainer: AppTokens.secondary,
        onSecondaryContainer: AppTokens.secondaryContainer,
        tertiary: AppTokens.tertiaryFixedDim,
        onTertiary: AppTokens.onTertiaryFixed,
        tertiaryContainer: AppTokens.tertiary,
        onTertiaryContainer: AppTokens.tertiaryContainer,
        error: Color(0xFFFFB4AB),
        onError: Color(0xFF690005),
        errorContainer: Color(0xFF93000A),
        onErrorContainer: Color(0xFFFFDAD6),
        surface: AppTokens.inverseSurface,
        onSurface: AppTokens.inverseOnSurface,
        onSurfaceVariant: AppTokens.outlineVariant,
        outline: AppTokens.outline,
        outlineVariant: AppTokens.surfaceContainerHigh,
      ),
      scaffoldBackgroundColor: const Color(0xFF1A1A2E),
      textTheme: TextTheme(
        displayLarge: AppTypography.displayFinancial,
        displayMedium: AppTypography.displayFinancialMobile,
        headlineLarge: AppTypography.headlineLg,
        headlineMedium: AppTypography.headlineMd,
        bodyLarge: AppTypography.bodyLg,
        bodyMedium: AppTypography.bodyMd,
        labelSmall: AppTypography.labelMono,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppTokens.inverseSurface,
        foregroundColor: AppTokens.inverseOnSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontFamily: 'Sora',
          color: AppTokens.primaryFixedDim,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF2A2A3E),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppTokens.primaryFixedDim,
        foregroundColor: AppTokens.onPrimaryFixed,
        elevation: 4,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2A2A3E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: const BorderSide(color: AppTokens.primaryFixedDim, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTokens.primaryFixedDim,
          foregroundColor: AppTokens.onPrimaryFixed,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppTokens.inverseSurface,
        selectedItemColor: AppTokens.secondaryFixedDim,
        unselectedItemColor: AppTokens.outline,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF3A3A4E),
        thickness: 1,
        space: 0,
      ),
    );
  }

  // ─── Backward-compatible aliases (old field names → new tokens) ───
  static const Color primaryLight = AppTokens.primary;
  static const Color primaryDark = AppTokens.primaryFixedDim;
  static const Color secondaryLight = AppTokens.secondary;
  static const Color secondaryDark = AppTokens.secondaryFixedDim;
  static const Color accentLight = AppTokens.tertiary;
  static const Color accentDark = AppTokens.tertiaryFixedDim;
  static const Color bgLight = AppTokens.background;
  static const Color bgDark = Color(0xFF2C1810);
  static const Color surfaceLight = AppTokens.surface;
  static const Color surfaceDark = AppTokens.inverseSurface;
  static const Color cardLight = AppTokens.surfaceWhite;
  static const Color cardDark = Color(0xFF3C2A1E);
  static const Color incomeLight = AppTokens.chartMatcha;
  static const Color incomeDark = AppTokens.chartMatcha;
  static const Color expenseLight = AppTokens.statusCritical;
  static const Color expenseDark = AppTokens.statusCritical;
  static const Color errorLight = AppTokens.error;
  static const Color errorDark = Color(0xFFEF5350);
  static const Color warningLight = AppTokens.statusCaution;
  static const Color warningDark = AppTokens.statusCaution;
  static const Color dividerLight = AppTokens.surfaceVariant;
  static const Color dividerDark = Color(0xFF4A3628);
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowDark = Color(0x3A000000);
  static const Color textPrimaryLight = AppTokens.onSurface;
  static const Color textPrimaryDark = AppTokens.inverseOnSurface;
  static const Color textSecondaryLight = AppTokens.onSurfaceVariant;
  static const Color textSecondaryDark = AppTokens.outline;
  static const Color textHintLight = AppTokens.outlineVariant;
  static const Color textHintDark = AppTokens.outline;
}
