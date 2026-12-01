import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Apple-Inspired Natural & Comfortable Palette
  static const Color gpCyanPrimary = Color(0xFF38746B);
  static const Color gpCyanLight = Color(0xFF639A91);
  static const Color gpCyanDark = Color(0xFF182826);

  static const Color walletNavyDeep = Color(0xFF1A2422);
  static const Color walletNavyMid = Color(0xFF253735);
  static const Color walletBlueElectric = Color(0xFF365E58);
  static const Color walletSkyAccent = Color(0xFF5D8F87);

  // Material 3 Light Theme Colors (Warm Apple Neutral + Natural Sage)
  static const Color gpPrimaryLight = Color(0xFF2E6B62);
  static const Color gpOnPrimaryLight = Color(0xFFFFFFFF);
  static const Color gpPrimaryContainerLight = Color(0xFFE4F0ED);
  static const Color gpOnPrimaryContainerLight = Color(0xFF163833);

  static const Color gpSecondaryLight = Color(0xFF3A3F45);
  static const Color gpOnSecondaryLight = Color(0xFFFFFFFF);
  static const Color gpSecondaryContainerLight = Color(0xFFEAECEF);
  static const Color gpOnSecondaryContainerLight = Color(0xFF1D1D1F);

  static const Color gpTertiaryLight = Color(0xFF4F7A65);
  static const Color gpOnTertiaryLight = Color(0xFFFFFFFF);
  static const Color gpTertiaryContainerLight = Color(0xFFE6F0EA);
  static const Color gpOnTertiaryContainerLight = Color(0xFF193226);

  static const Color gpBackgroundLight = Color(0xFFF5F5F7);
  static const Color gpOnBackgroundLight = Color(0xFF1D1D1F);
  static const Color gpSurfaceLight = Color(0xFFFFFFFF);
  static const Color gpOnSurfaceLight = Color(0xFF1D1D1F);
  static const Color gpSurfaceVariantLight = Color(0xFFEBEBF0);
  static const Color gpOnSurfaceVariantLight = Color(0xFF6E6E73);
  static const Color walletOutlineLight = Color(0xFFDCDCE2);

  // Material 3 Dark Theme Colors (Calm Apple OLED / Charcoal + Soft Sage)
  static const Color gpPrimaryDark = Color(0xFF6DB3A8);
  static const Color gpOnPrimaryDark = Color(0xFF0E2B27);
  static const Color gpPrimaryContainerDark = Color(0xFF1E3A36);
  static const Color gpOnPrimaryContainerDark = Color(0xFFD5EDE9);

  static const Color gpSecondaryDark = Color(0xFFB5BDC4);
  static const Color gpOnSecondaryDark = Color(0xFF1C1F22);
  static const Color gpSecondaryContainerDark = Color(0xFF2A2E33);
  static const Color gpOnSecondaryContainerDark = Color(0xFFE5E7EB);

  static const Color gpTertiaryDark = Color(0xFF7CB096);
  static const Color gpOnTertiaryDark = Color(0xFF102A1E);
  static const Color gpTertiaryContainerDark = Color(0xFF1E392D);
  static const Color gpOnTertiaryContainerDark = Color(0xFFD6EDE1);

  static const Color gpBackgroundDark = Color(0xFF000000);
  static const Color gpOnBackgroundDark = Color(0xFFF5F5F7);
  static const Color gpSurfaceDark = Color(0xFF1C1C1E);
  static const Color gpOnSurfaceDark = Color(0xFFF5F5F7);
  static const Color gpSurfaceVariantDark = Color(0xFF2C2C2E);
  static const Color gpOnSurfaceVariantDark = Color(0xFF98989D);
  static const Color walletOutlineDark = Color(0xFF38383A);

  // Comfortable Desaturated Icon & Semantic Accents
  static const Color gpOrangeAccent = Color(0xFFC26E5A);
  static const Color gpGreenAccent = Color(0xFF4A8B6F);
  static const Color walletGoldAccent = Color(0xFFC19248);
  static const Color walletPurpleAccent = Color(0xFF766F94);
  static const Color softSlateTint = Color(0xFF5D7382);
  static const Color softRoseTint = Color(0xFFB56969);
}

class MyGpTheme {
  MyGpTheme._();

  static const TextTheme _textTheme = TextTheme(
    headlineLarge: TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 32,
      height: 1.18,
      letterSpacing: -0.6,
    ),
    headlineMedium: TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 26,
      height: 1.22,
      letterSpacing: -0.4,
    ),
    headlineSmall: TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 22,
      height: 1.26,
      letterSpacing: -0.3,
    ),
    titleLarge: TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 19,
      height: 1.32,
      letterSpacing: -0.2,
    ),
    titleMedium: TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 16,
      height: 1.37,
      letterSpacing: -0.1,
    ),
    titleSmall: TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 14,
      height: 1.42,
    ),
    bodyLarge: TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 15,
      height: 1.47,
    ),
    bodyMedium: TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 14,
      height: 1.43,
    ),
    bodySmall: TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 12,
      height: 1.42,
    ),
    labelLarge: TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 14,
      height: 1.29,
    ),
    labelMedium: TextStyle(
      fontWeight: FontWeight.w500,
      fontSize: 12,
      height: 1.33,
    ),
    labelSmall: TextStyle(
      fontWeight: FontWeight.w500,
      fontSize: 11,
      height: 1.27,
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
      error: Color(0xFFB94A48),
      onError: Colors.white,
      errorContainer: Color(0xFFFBEAEA),
      onErrorContainer: Color(0xFF6B2220),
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
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.gpSurfaceLight,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.gpOnBackgroundLight,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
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
      error: Color(0xFFD67874),
      onError: Color(0xFF3A1210),
      errorContainer: Color(0xFF5B2523),
      onErrorContainer: Color(0xFFFBEAEA),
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
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.gpSurfaceDark,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.gpSurfaceVariantDark,
        contentTextStyle: const TextStyle(color: AppColors.gpOnSurfaceDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
