import 'package:flutter/material.dart';

/// Brand colours (Indian flag theme).
class AppColors {
  static const navy = Color(0xFF0B2A6F); // primary
  static const saffron = Color(0xFFFF9933); // accent
  static const saffronDk = Color(0xFFE8700A); // accent text / pressed
  static const green = Color(0xFF138808); // success
  static const greenText = Color(0xFF0F6E06); // success text
  static const cream = Color(0xFFFFF8F0); // background
  static const ink = Color(0xFF14213D); // text
  static const muted = Color(0xFF5A6478); // secondary text
  static const line = Color(0xFFEAE3D6); // borders
  static const white = Colors.white;

  // Soft tints used behind icons and on info boxes.
  static const navyTint = Color(0xFFEAF0FB);
  static const saffronTint = Color(0xFFFFF1E0);
  static const greenTint = Color(0xFFE6F4EF);
  static const pinkTint = Color(0xFFFDE7EE);
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.navy,
        primary: AppColors.navy,
        secondary: AppColors.saffron,
        surface: AppColors.white,
        error: const Color(0xFFC62828),
      ),
      scaffoldBackgroundColor: AppColors.cream,
    );

    // All text is 2 sizes smaller than the Material defaults (e.g. 14 → 12).
    // Styles that set fontSize below are already reduced by 2.
    // ThemeData's textTheme has no sizes yet; merge the Material 3 sizes
    // first so the -2 can be applied to every style.
    final text = Typography.englishLike2021.merge(base.textTheme).apply(
          bodyColor: AppColors.ink,
          displayColor: AppColors.ink,
          fontSizeDelta: -2,
        );

    return base.copyWith(
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w700, fontSize: 22),
        titleLarge: text.titleLarge
            ?.copyWith(fontWeight: FontWeight.w700, fontSize: 18),
        titleMedium: text.titleMedium
            ?.copyWith(fontWeight: FontWeight.w600, fontSize: 14),
        bodyMedium: text.bodyMedium?.copyWith(fontSize: 12),
        bodySmall:
            text.bodySmall?.copyWith(fontSize: 10, color: AppColors.muted),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: AppColors.white,
          minimumSize: const Size.fromHeight(52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.line, width: 1.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.saffronDk,
          textStyle: const TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        hintStyle: const TextStyle(color: AppColors.muted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.saffron, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.navy,
        checkmarkColor: AppColors.white,
        side: const BorderSide(color: AppColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: const TextStyle(
            fontFamily: 'Poppins', fontSize: 11, color: AppColors.ink),
        secondaryLabelStyle: const TextStyle(
            fontFamily: 'Poppins', fontSize: 11, color: AppColors.white),
      ),
      dividerTheme:
          const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.ink,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
