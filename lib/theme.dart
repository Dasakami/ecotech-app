import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  static const EdgeInsets paddingXs = EdgeInsets.all(xs);
  static const EdgeInsets paddingSm = EdgeInsets.all(sm);
  static const EdgeInsets paddingMd = EdgeInsets.all(md);
  static const EdgeInsets paddingLg = EdgeInsets.all(lg);
  static const EdgeInsets paddingXl = EdgeInsets.all(xl);

  static const EdgeInsets horizontalMd = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets verticalMd = EdgeInsets.symmetric(vertical: md);
}

class AppRadius {
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}

extension TextStyleExtensions on TextStyle {
  TextStyle get bold => copyWith(fontWeight: FontWeight.bold);
  TextStyle get semiBold => copyWith(fontWeight: FontWeight.w600);
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);
  TextStyle withColor(Color color) => copyWith(color: color);
  TextStyle withSize(double size) => copyWith(fontSize: size);
}

class EcoColors {
  // Primary Green Palette
  static const primary = Color(0xFF2E7D32); // Forest Green
  static const primaryLight = Color(0xFF60AD5E);
  static const primaryDark = Color(0xFF005005);
  
  // Secondary / Accents
  static const secondary = Color(0xFF81C784); // Light Green
  static const accent = Color(0xFF69F0AE); // Bright Mint

  // Backgrounds & Surfaces
  static const background = Color(0xFFF5F5F5); // Light Grey
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFEEEEEE);

  // Text
  static const textPrimary = Color(0xFF212121);
  static const textSecondary = Color(0xFF757575);
  
  // Functional
  static const error = Color(0xFFD32F2F);
  static const success = Color(0xFF388E3C);
}

ThemeData get ecoTheme => ThemeData(
  useMaterial3: true,
  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: EcoColors.primary,
    onPrimary: Colors.white,
    primaryContainer: EcoColors.secondary,
    onPrimaryContainer: EcoColors.primaryDark,
    secondary: EcoColors.secondary,
    onSecondary: Colors.white,
    error: EcoColors.error,
    onError: Colors.white,
    surface: EcoColors.surface,
    onSurface: EcoColors.textPrimary,
  ),
  scaffoldBackgroundColor: EcoColors.background,
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: GoogleFonts.poppins(
      color: EcoColors.textPrimary,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
    iconTheme: const IconThemeData(color: EcoColors.textPrimary),
  ),
  textTheme: TextTheme(
    displayLarge: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold, color: EcoColors.textPrimary),
    displayMedium: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: EcoColors.textPrimary),
    titleLarge: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600, color: EcoColors.textPrimary),
    titleMedium: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: EcoColors.textPrimary),
    bodyLarge: GoogleFonts.roboto(fontSize: 16, color: EcoColors.textPrimary),
    bodyMedium: GoogleFonts.roboto(fontSize: 14, color: EcoColors.textPrimary),
    labelLarge: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
  ),
  cardTheme: CardThemeData(
    color: EcoColors.surface,
    elevation: 8,
    shadowColor: Colors.black.withOpacity(0.1),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: EcoColors.primary,
      foregroundColor: Colors.white,
      elevation: 4,
      shadowColor: EcoColors.primary.withOpacity(0.4),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: EcoColors.surface,
    contentPadding: const EdgeInsets.all(20),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: EcoColors.primary, width: 2),
    ),
    hintStyle: GoogleFonts.roboto(color: EcoColors.textSecondary),
  ),
);
