import 'package:flutter/material.dart';

/// Incendia design tokens.
///
/// The look borrows from three references:
/// - Apple: large, tightly tracked headlines, generous whitespace, pill buttons.
/// - Netflix: dark cinematic surfaces and horizontally scrolling card rails.
/// - Notion: calm off-white sections, hairline borders, icon-led cards.
class AppColors {
  AppColors._();

  // Dark, cinematic surfaces.
  static const ink = Color(0xFF0B0B0C);
  static const inkRaised = Color(0xFF161618);
  static const inkCard = Color(0xFF1E1E21);
  static const inkBorder = Color(0xFF2C2C30);

  // Light, editorial surfaces.
  static const paper = Color(0xFFFFFFFF);
  static const paperSoft = Color(0xFFF7F7F5);
  static const hairline = Color(0xFFE9E9E7);

  // Text.
  static const text = Color(0xFF1D1D1F);
  static const textMuted = Color(0xFF6E6E73);
  static const textOnDark = Color(0xFFF5F5F7);
  static const textOnDarkMuted = Color(0xFFA1A1A6);

  // Brand: the "flame".
  static const flame = Color(0xFFF97316);
  static const ember = Color(0xFFF59E0B);
  static const spark = Color(0xFFEF4444);

  static const whatsapp = Color(0xFF25D366);

  static const flameGradient = LinearGradient(
    colors: [spark, flame, ember],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

class Breakpoints {
  Breakpoints._();

  static const mobile = 720.0;
  static const tablet = 1024.0;
  static const contentMax = 1180.0;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobile;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= mobile && w < tablet;
  }
}

class AppText {
  AppText._();

  /// Bundled in assets/fonts/inter (SIL Open Font License).
  static const fontFamily = 'Inter';

  static TextStyle _base(double size, FontWeight weight, double tracking,
          double height, Color color) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: tracking,
        height: height,
        color: color,
      );

  /// Hero headline. Scales down on small screens.
  static TextStyle display(BuildContext context, {Color color = AppColors.text}) {
    final w = MediaQuery.sizeOf(context).width;
    final size = w < Breakpoints.mobile ? 44.0 : (w < Breakpoints.tablet ? 64.0 : 84.0);
    return _base(size, FontWeight.w800, -size * 0.035, 1.02, color);
  }

  static TextStyle headline(BuildContext context, {Color color = AppColors.text}) {
    final size = Breakpoints.isMobile(context) ? 32.0 : 52.0;
    return _base(size, FontWeight.w700, -size * 0.03, 1.08, color);
  }

  static TextStyle title({Color color = AppColors.text, double size = 22}) =>
      _base(size, FontWeight.w700, -0.4, 1.2, color);

  static TextStyle lead(BuildContext context, {Color color = AppColors.textMuted}) {
    final size = Breakpoints.isMobile(context) ? 18.0 : 22.0;
    return _base(size, FontWeight.w400, -0.2, 1.45, color);
  }

  static TextStyle body({Color color = AppColors.textMuted, double size = 16}) =>
      _base(size, FontWeight.w400, -0.1, 1.6, color);

  static TextStyle label({Color color = AppColors.text, double size = 15}) =>
      _base(size, FontWeight.w600, -0.1, 1.3, color);

  static TextStyle eyebrow({Color color = AppColors.flame}) =>
      _base(13, FontWeight.w700, 1.4, 1.2, color);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: AppText.fontFamily,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.flame,
      primary: AppColors.flame,
      surface: AppColors.paper,
    ),
    scaffoldBackgroundColor: AppColors.paper,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.paperSoft,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: AppText.body(size: 15),
      floatingLabelStyle: AppText.label(color: AppColors.flame, size: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.flame, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.spark),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.paperSoft,
      selectedColor: AppColors.flame.withValues(alpha: 0.12),
      side: const BorderSide(color: AppColors.hairline),
      shape: const StadiumBorder(),
      labelStyle: AppText.label(size: 14),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.inkRaised,
      contentTextStyle: AppText.body(color: AppColors.textOnDark, size: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
