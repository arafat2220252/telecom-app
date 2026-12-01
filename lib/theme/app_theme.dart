import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Modern Mobile Wallet Brand & Fintech Palette
  static const Color gpCyanPrimary = Color(0xFF0088FF);
  static const Color gpCyanLight = Color(0xFF38B6FF);
  static const Color gpCyanDark = Color(0xFF0B2545);

  static const Color walletNavyDeep = Color(0xFF0A1428);
  static const Color walletNavyMid = Color(0xFF13294B);
  static const Color walletBlueElectric = Color(0xFF0077E6);
  static const Color walletSkyAccent = Color(0xFF00B4D8);

  // Material 3 Light Theme Colors
  static const Color gpPrimaryLight = Color(0xFF0077E6);
  static const Color gpOnPrimaryLight = Color(0xFFFFFFFF);
  static const Color gpPrimaryContainerLight = Color(0xFFE5F2FF);
  static const Color gpOnPrimaryContainerLight = Color(0xFF0A2540);

  static const Color gpSecondaryLight = Color(0xFF0F2942);
  static const Color gpOnSecondaryLight = Color(0xFFFFFFFF);
  static const Color gpSecondaryContainerLight = Color(0xFFEAF0F7);
  static const Color gpOnSecondaryContainerLight = Color(0xFF13294B);

  static const Color gpTertiaryLight = Color(0xFF00A884);
  static const Color gpOnTertiaryLight = Color(0xFFFFFFFF);
  static const Color gpTertiaryContainerLight = Color(0xFFE3F9F3);
  static const Color gpOnTertiaryContainerLight = Color(0xFF00382B);

  static const Color gpBackgroundLight = Color(0xFFF4F7FC);
  static const Color gpOnBackgroundLight = Color(0xFF0F172A);
  static const Color gpSurfaceLight = Color(0xFFFFFFFF);
  static const Color gpOnSurfaceLight = Color(0xFF0F172A);
  static const Color gpSurfaceVariantLight = Color(0xFFE8EEF7);
  static const Color gpOnSurfaceVariantLight = Color(0xFF64748B);
  static const Color walletOutlineLight = Color(0xFFE2E8F0);

  // Material 3 Dark Theme Colors
  static const Color gpPrimaryDark = Color(0xFF4DA8FF);
  static const Color gpOnPrimaryDark = Color(0xFF002447);
  static const Color gpPrimaryContainerDark = Color(0xFF14355B);
  static const Color gpOnPrimaryContainerDark = Color(0xFFD6ECFF);

  static const Color gpSecondaryDark = Color(0xFF93C5FD);
  static const Color gpOnSecondaryDark = Color(0xFF0B2239);
  static const Color gpSecondaryContainerDark = Color(0xFF1B2B44);
  static const Color gpOnSecondaryContainerDark = Color(0xFFDBEAFE);

  static const Color gpTertiaryDark = Color(0xFF2EE6B5);
  static const Color gpOnTertiaryDark = Color(0xFF00382A);
  static const Color gpTertiaryContainerDark = Color(0xFF0D3D34);
  static const Color gpOnTertiaryContainerDark = Color(0xFFC5FCEE);

  static const Color gpBackgroundDark = Color(0xFF090F1A);
  static const Color gpOnBackgroundDark = Color(0xFFF1F5F9);
  static const Color gpSurfaceDark = Color(0xFF111A2B);
  static const Color gpOnSurfaceDark = Color(0xFFF1F5F9);
  static const Color gpSurfaceVariantDark = Color(0xFF1C273D);
  static const Color gpOnSurfaceVariantDark = Color(0xFF94A3B8);
  static const Color walletOutlineDark = Color(0xFF23324D);

  // Fintech Semantic Accents
  static const Color gpOrangeAccent = Color(0xFFFF6B4A);
  static const Color gpGreenAccent = Color(0xFF00C48C);
  static const Color walletGoldAccent = Color(0xFFF5A623);
  static const Color walletPurpleAccent = Color(0xFF6C5CE7);
}

class MyGpTheme {
  MyGpTheme._();

  static const TextTheme _textTheme = TextTheme(
    headlineLarge: TextStyle(
      fontWeight: FontWeight.w800,
      fontSize: 32,
      height: 1.19,
      letterSpacing: -0.5,
    ),
    headlineMedium: TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 26,
      height: 1.23,
      letterSpacing: -0.3,
    ),
    headlineSmall: TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 22,
      height: 1.27,
      letterSpacing: -0.2,
    ),
    titleLarge: TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 19,
      height: 1.32,
      letterSpacing: -0.1,
    ),
    titleMedium: TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 16,
      height: 1.37,
    ),
    titleSmall: TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 14,
      height: 1.43,
    ),
    bodyLarge: TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 15,
      height: 1.47,
      letterSpacing: 0.1,
    ),
    bodyMedium: TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 14,
      height: 1.43,
      letterSpacing: 0.1,
    ),
    bodySmall: TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 12,
      height: 1.42,
      letterSpacing: 0.15,
    ),
    labelLarge: TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 14,
      height: 1.29,
      letterSpacing: 0.1,
    ),
    labelMedium: TextStyle(
      fontWeight: FontWeight.w500,
      fontSize: 12,
      height: 1.33,
      letterSpacing: 0.2,
    ),
    labelSmall: TextStyle(
      fontWeight: FontWeight.w500,
      fontSize: 11,
      height: 1.27,
      letterSpacing: 0.3,
    ),
  );

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.gpPrimaryLight,
      onPrimary: AppColors.gpOnPrimaryLight,
      primaryContainer: AppColors.gpPrimaryContainerLight,
      onPrimaryContainer: AppColors.gpOnPrimaryContainerLight,
      secondary: AppColors.gpSecondaryLight,
      onSecondary: AppColors.gpOnSecondaryLight,
      secondaryContainer: AppColors.gpSecondaryContainerLight,
      onSecondaryContainer: AppColors.gpOnSecondaryContainerLight,
      tertiary: AppColors.gpTertiaryLight,
      onTertiary: AppColors.gpOnTertiaryLight,
      tertiaryContainer: AppColors.gpTertiaryContainerLight,
      onTertiaryContainer: AppColors.gpOnTertiaryContainerLight,
      error: Color(0xFFDC2626),
      onError: Colors.white,
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF7F1D1D),
      surface: AppColors.gpSurfaceLight,
      onSurface: AppColors.gpOnSurfaceLight,
      surfaceContainerHighest: AppColors.gpSurfaceVariantLight,
      onSurfaceVariant: AppColors.gpOnSurfaceVariantLight,
      outline: AppColors.walletOutlineLight,
      outlineVariant: AppColors.walletOutlineLight,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.gpBackgroundLight,
      textTheme: _textTheme.apply(
        bodyColor: AppColors.gpOnBackgroundLight,
        displayColor: AppColors.gpOnBackgroundLight,
      ),
      dividerColor: AppColors.walletOutlineLight,
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.gpPrimaryDark,
      onPrimary: AppColors.gpOnPrimaryDark,
      primaryContainer: AppColors.gpPrimaryContainerDark,
      onPrimaryContainer: AppColors.gpOnPrimaryContainerDark,
      secondary: AppColors.gpSecondaryDark,
      onSecondary: AppColors.gpOnSecondaryDark,
      secondaryContainer: AppColors.gpSecondaryContainerDark,
      onSecondaryContainer: AppColors.gpOnSecondaryContainerDark,
      tertiary: AppColors.gpTertiaryDark,
      onTertiary: AppColors.gpOnTertiaryDark,
      tertiaryContainer: AppColors.gpTertiaryContainerDark,
      onTertiaryContainer: AppColors.gpOnTertiaryContainerDark,
      error: Color(0xFFF87171),
      onError: Color(0xFF450A0A),
      errorContainer: Color(0xFF7F1D1D),
      onErrorContainer: Color(0xFFFEE2E2),
      surface: AppColors.gpSurfaceDark,
      onSurface: AppColors.gpOnSurfaceDark,
      surfaceContainerHighest: AppColors.gpSurfaceVariantDark,
      onSurfaceVariant: AppColors.gpOnSurfaceVariantDark,
      outline: AppColors.walletOutlineDark,
      outlineVariant: AppColors.walletOutlineDark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.gpBackgroundDark,
      textTheme: _textTheme.apply(
        bodyColor: AppColors.gpOnBackgroundDark,
        displayColor: AppColors.gpOnBackgroundDark,
      ),
      dividerColor: AppColors.walletOutlineDark,
    );
  }
}
