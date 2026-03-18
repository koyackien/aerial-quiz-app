import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_constants.dart';

class AppTheme {
  AppTheme._();

  // ─── Light Theme ────────────────────────────────────────────────────────
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
          primary: AppColors.primary,
          surface: AppColors.surface,
          error: AppColors.error,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.black,
          elevation: 0,
          scrolledUnderElevation: 0.5,
          titleTextStyle: TextStyle(
            fontFamily: 'Inter',
            fontSize: AppTextSize.lg,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
          iconTheme: IconThemeData(color: AppColors.grey700),
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.mdAll,
            side: const BorderSide(color: AppColors.grey300, width: 0.5),
          ),
          margin: EdgeInsets.zero,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.smAll,
            ),
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: AppTextSize.base,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary, width: 1),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.smAll,
            ),
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: AppTextSize.base,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: AppTextSize.base,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.grey100,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base,
            vertical: AppSpacing.md,
          ),
          border: OutlineInputBorder(
            borderRadius: AppRadius.smAll,
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.smAll,
            borderSide: const BorderSide(color: AppColors.grey300, width: 0.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppRadius.smAll,
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: AppRadius.smAll,
            borderSide: const BorderSide(color: AppColors.error, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: AppRadius.smAll,
            borderSide: const BorderSide(color: AppColors.error, width: 1.5),
          ),
          hintStyle: const TextStyle(
            fontFamily: 'Inter',
            color: AppColors.grey500,
            fontSize: AppTextSize.base,
          ),
          labelStyle: const TextStyle(
            fontFamily: 'Inter',
            color: AppColors.grey700,
            fontSize: AppTextSize.base,
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.grey300,
          thickness: 0.5,
          space: 0,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.grey900,
          contentTextStyle: const TextStyle(
            fontFamily: 'Inter',
            color: AppColors.white,
            fontSize: AppTextSize.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.smAll,
          ),
          behavior: SnackBarBehavior.floating,
        ),
        textTheme: _textTheme(AppColors.black),
      );

  // ─── Text Theme ─────────────────────────────────────────────────────────
  static TextTheme _textTheme(Color color) => TextTheme(
        displayLarge: TextStyle(fontFamily: 'Inter', fontSize: AppTextSize.xl4, fontWeight: FontWeight.w700, color: color),
        displayMedium: TextStyle(fontFamily: 'Inter', fontSize: AppTextSize.xl3, fontWeight: FontWeight.w700, color: color),
        headlineLarge: TextStyle(fontFamily: 'Inter', fontSize: AppTextSize.xl2, fontWeight: FontWeight.w700, color: color),
        headlineMedium: TextStyle(fontFamily: 'Inter', fontSize: AppTextSize.xl, fontWeight: FontWeight.w600, color: color),
        headlineSmall: TextStyle(fontFamily: 'Inter', fontSize: AppTextSize.lg, fontWeight: FontWeight.w600, color: color),
        titleLarge: TextStyle(fontFamily: 'Inter', fontSize: AppTextSize.md, fontWeight: FontWeight.w600, color: color),
        titleMedium: TextStyle(fontFamily: 'Inter', fontSize: AppTextSize.base, fontWeight: FontWeight.w500, color: color),
        bodyLarge: TextStyle(fontFamily: 'Inter', fontSize: AppTextSize.base, fontWeight: FontWeight.w400, color: color),
        bodyMedium: TextStyle(fontFamily: 'Inter', fontSize: AppTextSize.sm, fontWeight: FontWeight.w400, color: color),
        labelLarge: TextStyle(fontFamily: 'Inter', fontSize: AppTextSize.base, fontWeight: FontWeight.w600, color: color),
        labelSmall: TextStyle(fontFamily: 'Inter', fontSize: AppTextSize.xs, fontWeight: FontWeight.w500, color: color),
      );
}
