import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Requested palette from reference image
  static const Color toneOrange = Color(0xFFFBAB57);
  static const Color toneSand = Color(0xFFFEC674);
  static const Color toneCharcoal = Color(0xFF222222);
  static const Color toneCream = Color(0xFFFFF3E2);

  // Legacy aliases used in UI code
  static const Color primaryPink = toneOrange;
  static const Color primaryLavender = toneSand;
  static const Color primaryMint = toneCream;
  static const Color primaryPeach = Color(0xFFFFE2B8);
  static const Color primarySky = Color(0xFFE8ECF3);

  // Background
  static const Color bgLight = Color(0xFFE6E9F0);
  static const Color bgCard = toneCream;
  static const Color bgDark = toneCharcoal;

  // Surface colors
  static const Color surfacePink = Color(0xFFFFE8C8);
  static const Color surfaceLavender = Color(0xFFFFE1B0);
  static const Color surfaceMint = Color(0xFFF7E7CF);
  static const Color surfacePeach = Color(0xFFFFD9AA);
  static const Color surfaceSky = Color(0xFFF6ECDE);

  // Text
  static const Color textPrimary = toneCharcoal;
  static const Color textSecondary = Color(0xFF5C564E);
  static const Color textLight = Color(0xFF8A8278);
  static const Color textOnDark = toneCream;

  // Accents
  static const Color todayHighlight = toneOrange;
  static const Color holidayColor = Color(0xFFD96C3D);
  static const Color fullMoonColor = toneOrange;
  static const Color weekendColor = Color(0xFFB66E31);
  static const Color sabbathColor = toneSand;

  // Gradient pairs
  static const List<Color> headerGradient = [toneSand, toneOrange];

  static const List<Color> cardGradient = [toneCream, Color(0xFFFFE3BA)];

  static const List<Color> accentGradient = [toneOrange, toneSand];
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryPink,
        brightness: Brightness.light,
        primary: AppColors.primaryPink,
        secondary: AppColors.primaryLavender,
        tertiary: AppColors.primaryPeach,
        surface: AppColors.bgCard,
      ),
      scaffoldBackgroundColor: AppColors.bgLight,
      textTheme: GoogleFonts.poppinsTextTheme().copyWith(
        displayLarge: GoogleFonts.poppins(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        titleMedium: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textPrimary,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
        bodySmall: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w400,
          color: AppColors.textLight,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: AppColors.bgCard,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.textOnDark,
        ),
        iconTheme: const IconThemeData(color: AppColors.textOnDark),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryPink,
        foregroundColor: AppColors.textPrimary,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryPink,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
