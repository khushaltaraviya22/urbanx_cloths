import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1A1A1A);
  static const Color primaryLight = Color(0xFF2D2D2D);
  static const Color primaryDark = Color(0xFF0D0D0D);

  static const Color accent = Color(0xFFD4A574);
  static const Color accentLight = Color(0xFFE8C9A0);
  static const Color accentDark = Color(0xFFB8864E);

  static const Color secondary = Color(0xFFCF6679);

  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF8F6F3);
  static const Color cream = Color(0xFFFAF7F2);
  static const Color lightGrey = Color(0xFFF0EDED);
  static const Color mediumGrey = Color(0xFFB0ABA5);
  static const Color darkGrey = Color(0xFF6B6B6B);
  static const Color charcoal = Color(0xFF333333);
  static const Color black = Color(0xFF000000);

  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF42A5F5);

  static const Color saleBadge = Color(0xFFE53935);
  static const Color saleBackground = Color(0xFFFFF0F0);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A1A1A), Color(0xFF333333)],
  );
}
