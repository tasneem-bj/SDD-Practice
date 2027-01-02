import 'package:flutter/material.dart';

/// The colors of the Stitch designs, with the names used there.
abstract final class AppColors {
  static const surface = Color(0xFFFFFCF7);
  static const surfaceCard = Color(0xFFFFFFFF);
  static const onSurface = Color(0xFF2F3A56);
  static const onSurfaceSubtle = Color(0xFF535E7C);
  static const secondaryText = Color(0xFF7A8299);
  static const primary = Color(0xFF89C7F1);
  static const primaryAction = Color(0xFF6BB0E1);
  static const onPrimaryAction = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFC2E4F8);
  static const onPrimaryContainer = Color(0xFF2F3A56);
  static const deepBlue = Color(0xFF5BA8DE);
  static const boyTint = Color(0xFFEAF5FC);
  static const accent = Color(0xFFF5F593);
  static const outline = Color(0xFFDDE3E9);
  static const outlineStrong = Color(0xFFC1C7CD);

  /// A field with an error, and the button of a permanent deletion.
  static const error = Color(0xFFE8837A);
  static const onError = Color(0xFF2C3651);
  static const errorContainer = Color(0xFFFFEDEA);
  static const errorText = Color(0xFFB35A53);

  /// The box at the top of a form.
  static const errorBox = Color(0xFFFDECEA);
  static const errorBoxBorder = Color(0xFFF3B5AE);
  static const errorBoxIcon = Color(0xFFD9534F);
  static const errorBoxText = Color(0xFFB23B32);

  static const success = Color(0xFF9ED9B8);
  static const successTint = Color(0xFFE3F5EC);
  static const successIcon = Color(0xFF4FB386);

  static const cardShadow = Color(0x0F2F3A56);
  static const buttonShadow = Color(0x1A2F3A56);
  static const destructiveShadow = Color(0x47E8837A);
  static const dialogShadow = Color(0x382F3A56);

  /// Over the screen behind a dialog.
  static const dialogBarrier = Color(0x662F3A56);
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Between the content and the sides of the screen.
  static const double page = 20;
}

abstract final class AppRadius {
  static const double box = 12;
  static const double field = 16;
  static const double card = 20;
  static const double dialog = 24;
}

abstract final class AppTheme {
  static const fontFamily = 'Tajawal';

  /// The designs have a light theme only.
  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.primaryAction,
      onPrimary: AppColors.onPrimaryAction,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.onSurfaceSubtle,
      outline: AppColors.outline,
      error: AppColors.error,
      onError: AppColors.onError,
      errorContainer: AppColors.errorContainer,
    );

    return ThemeData(
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.surface,
      textTheme: _textTheme,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.onSurface,
        contentTextStyle: _textTheme.bodyMedium?.copyWith(
          color: AppColors.surfaceCard,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.onPrimaryContainer,
          textStyle: _textTheme.labelMedium,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        ),
      ),
    );
  }

  static final _textTheme = TextTheme(
    displayLarge: _style(36, 44, FontWeight.w800),
    displayMedium: _style(28, 36, FontWeight.w800),
    headlineMedium: _style(22, 30, FontWeight.w700),
    titleMedium: _style(15, 22, FontWeight.w700),
    bodyLarge: _style(16, 24, FontWeight.w400),
    bodyMedium: _style(14, 22, FontWeight.w400),
    bodySmall: _style(12, 18, FontWeight.w400),
    labelLarge: _style(16, 22, FontWeight.w700),
    labelMedium: _style(14, 20, FontWeight.w500),
    labelSmall: _style(12, 16, FontWeight.w500),
  );

  static TextStyle _style(double size, double lineHeight, FontWeight weight) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      letterSpacing: 0,
      color: AppColors.onSurface,
    );
  }
}
