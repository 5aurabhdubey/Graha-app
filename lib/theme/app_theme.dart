import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central design tokens — kept identical in spirit to the marketing site
/// (midnight indigo base, temple-gold accent, sindoor + lavender highlights)
/// so the app and the landing page read as one product.
class AppColors {
  static const midnight = Color(0xFF100D24);
  static const midnight2 = Color(0xFF1A1640);
  static const midnight3 = Color(0xFF221C50);
  static const gold = Color(0xFFD9A94F);
  static const goldSoft = Color(0xFFE8C383);
  static const sindoor = Color(0xFFB3453F);
  static const lavender = Color(0xFFB9A8E0);
  static const ivory = Color(0xFFF4EFE4);
  static const ivoryDim = Color(0xFFBEB6D4);
  static const line = Color(0x1FF4EFE4); // ivory @ 12% opacity
  static const success = Color(0xFF8FD19E);
}

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.midnight,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.gold,
        secondary: AppColors.sindoor,
        tertiary: AppColors.lavender,
        surface: AppColors.midnight2,
        onSurface: AppColors.ivory,
      ),
      textTheme: TextTheme(
        // Display face — carved / inscription feel, used sparingly for headlines
        displayLarge: GoogleFonts.cinzel(
          color: AppColors.ivory,
          fontWeight: FontWeight.w600,
          fontSize: 32,
          height: 1.1,
        ),
        displayMedium: GoogleFonts.cinzel(
          color: AppColors.ivory,
          fontWeight: FontWeight.w600,
          fontSize: 24,
        ),
        titleLarge: GoogleFonts.cinzel(
          color: AppColors.ivory,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
        // Body face — clean, readable, does the heavy lifting
        bodyLarge: GoogleFonts.karla(color: AppColors.ivory, fontSize: 16, height: 1.5),
        bodyMedium: GoogleFonts.karla(color: AppColors.ivoryDim, fontSize: 14, height: 1.5),
        labelSmall: GoogleFonts.spaceMono(
          color: AppColors.goldSoft,
          fontSize: 11,
          letterSpacing: 1.2,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.midnight.withOpacity(0.9),
        elevation: 0,
        titleTextStyle: GoogleFonts.cinzel(
          color: AppColors.ivory,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.midnight,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.karla(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ivoryDim,
          side: const BorderSide(color: AppColors.line),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.midnight2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.gold),
        ),
        labelStyle: GoogleFonts.karla(color: AppColors.ivoryDim),
      ),
      dividerColor: AppColors.line,
    );
  }
}
