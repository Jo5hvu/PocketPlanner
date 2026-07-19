import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF08A87D);
  static const primaryDark = Color(0xFF057764);
  static const primaryLight = Color(0xFFDDF8EF);
  static const background = Color(0xFFF6F8FC);
  static const surface = Colors.white;
  static const navy = Color(0xFF0F1B33);
  static const muted = Color(0xFF68738A);
  static const border = Color(0xFFE8ECF3);
  static const income = Color(0xFF08AD67);
  static const expense = Color(0xFFFF4961);
  static const blue = Color(0xFF2F8AF5);
  static const orange = Color(0xFFFF9418);
  static const green = Color(0xFF4EC96B);
  static const purple = Color(0xFF8462E8);
  static const amber = Color(0xFFFFB20F);
}

abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class AppRadii {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const pill = 999.0;
}

abstract final class AppShadows {
  static const card = [
    BoxShadow(color: Color(0x0F15213A), blurRadius: 24, offset: Offset(0, 8)),
  ];
}

abstract final class AppTypography {
  static const fontFamily = 'sans-serif';

  static TextTheme textTheme(Brightness brightness) {
    final primary = brightness == Brightness.light
        ? AppColors.navy
        : Colors.white;
    final secondary = brightness == Brightness.light
        ? AppColors.muted
        : const Color(0xFFAEB8CA);
    return TextTheme(
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
        color: primary,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.35,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      bodyLarge: TextStyle(fontSize: 15, height: 1.45, color: primary),
      bodyMedium: TextStyle(fontSize: 13, height: 1.4, color: secondary),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: secondary,
      ),
    );
  }
}
