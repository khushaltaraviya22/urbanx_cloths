import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static TextStyle h1 = GoogleFonts.playfairDisplay(
    fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: -0.5, height: 1.2,
  );
  static TextStyle h2 = GoogleFonts.playfairDisplay(
    fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.primary, height: 1.3,
  );
  static TextStyle h3 = GoogleFonts.playfairDisplay(
    fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.primary, height: 1.3,
  );
  static TextStyle h4 = GoogleFonts.dmSans(
    fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primary, height: 1.4,
  );
  static TextStyle bodyLarge = GoogleFonts.dmSans(
    fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.charcoal, height: 1.5,
  );
  static TextStyle bodyMedium = GoogleFonts.dmSans(
    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.charcoal, height: 1.5,
  );
  static TextStyle bodySmall = GoogleFonts.dmSans(
    fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.darkGrey, height: 1.4,
  );
  static TextStyle labelLarge = GoogleFonts.dmSans(
    fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary, letterSpacing: 0.8,
  );
  static TextStyle labelMedium = GoogleFonts.dmSans(
    fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.darkGrey, letterSpacing: 0.5,
  );
  static TextStyle labelSmall = GoogleFonts.dmSans(
    fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.mediumGrey, letterSpacing: 0.5,
  );
  static TextStyle price = GoogleFonts.dmSans(
    fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary,
  );
  static TextStyle priceStrikethrough = GoogleFonts.dmSans(
    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.mediumGrey, decoration: TextDecoration.lineThrough,
  );
  static TextStyle salePrice = GoogleFonts.dmSans(
    fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.saleBadge,
  );
  static TextStyle button = GoogleFonts.dmSans(
    fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1.2,
  );
  static TextStyle sectionHeader = GoogleFonts.dmSans(
    fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.darkGrey, letterSpacing: 2.0,
  );
}
