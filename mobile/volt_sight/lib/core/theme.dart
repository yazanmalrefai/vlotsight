import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colours taken from the screen designs (dark theme only).
class AppColors {
  static const background = Color(0xFF0E0F12);
  static const card = Color(0xFF17191D);
  static const cardRaised = Color(0xFF1F2228);
  static const border = Color(0xFF262A30);
  static const amber = Color(0xFFF2B84B);
  static const slate = Color(0xFF7B9BD8);
  static const slateFill = Color(0xFF2C3B57);
  static const green = Color(0xFF4CC38A);
  static const coral = Color(0xFFEF6B5F);
  static const text = Color(0xFFF2F3F5);
  static const textMuted = Color(0xFF9AA0A8);
  static const textFaint = Color(0xFF5F6670);
}

class AppTheme {
  static const radius = 20.0;

  static ThemeData dark(String language) {
    final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
    final textTheme = (language == 'ar'
            ? GoogleFonts.ibmPlexSansArabicTextTheme(base.textTheme)
            : GoogleFonts.interTextTheme(base.textTheme))
        .apply(bodyColor: AppColors.text, displayColor: AppColors.text);

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: c, width: w),
        );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.amber,
        onPrimary: Colors.black,
        secondary: AppColors.slate,
        surface: AppColors.card,
        onSurface: AppColors.text,
        error: AppColors.coral,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 16),
        floatingLabelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 16),
        hintStyle: const TextStyle(color: AppColors.textFaint),
        helperStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        errorStyle: const TextStyle(color: AppColors.coral, fontSize: 14),
        errorMaxLines: 3,
        helperMaxLines: 2,
        contentPadding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        border: border(AppColors.border),
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.amber),
        errorBorder: border(AppColors.coral, 1.5),
        focusedErrorBorder: border(AppColors.coral, 1.5),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.amber,
          foregroundColor: Colors.black,
          disabledBackgroundColor: AppColors.amber.withValues(alpha: 0.35),
          disabledForegroundColor: Colors.black54,
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.text,
          minimumSize: const Size.fromHeight(56),
          side: const BorderSide(color: AppColors.border),
          shape: const StadiumBorder(),
          textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.textMuted),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? AppColors.amber : Colors.transparent),
        checkColor: const WidgetStatePropertyAll(Colors.black),
        side: const BorderSide(color: AppColors.textMuted, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.cardRaised,
        contentTextStyle: TextStyle(color: AppColors.text),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.background,
        indicatorColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? AppColors.amber : AppColors.textMuted)),
        labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontSize: 13,
            color: s.contains(WidgetState.selected) ? AppColors.amber : AppColors.textMuted)),
      ),
      dividerColor: AppColors.border,
    );
  }
}
