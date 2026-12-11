import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color primaryGreenLight = Color(0xFF4CAF50);
  static const Color secondaryGreen = Color(0xFF81C784);
  static const Color accentGreen = Color(0xFFA5D6A7);
  static const Color backgroundWhite = Color(0xFFFAFAFA);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFF1F8E9);
  static const Color textPrimary = Color(0xFF1B2E1B);
  static const Color textSecondary = Color(0xFF546E54);
  static const Color textHint = Color(0xFF9E9E9E);
  static const Color dividerColor = Color(0xFFE0E0E0);
  static const Color errorColor = Color(0xFFD32F2F);
  static const Color warningColor = Color(0xFFF57F17);
  static const Color successColor = Color(0xFF388E3C);
  static const Color safeColor = Color(0xFF43A047);
  static const Color cautionColor = Color(0xFFFFA000);
  static const Color dangerColor = Color(0xFFE53935);
  static const Color unknownColor = Color(0xFF757575);

  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGreen, primary: primaryGreen,
        secondary: secondaryGreen, surface: surfaceWhite,
        error: errorColor, brightness: Brightness.light),
      scaffoldBackgroundColor: backgroundWhite,
    );
    return base.copyWith(
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceWhite, foregroundColor: textPrimary, elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: textPrimary)),
      cardTheme: CardThemeData(
        color: surfaceWhite, elevation: 2,
        shadowColor: primaryGreen.withAlpha(30),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen, foregroundColor: surfaceWhite, elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600))),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryGreen,
          side: const BorderSide(color: primaryGreen, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600))),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryGreen,
          textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600))),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: const Color(0xFFF5F5F5),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: dividerColor)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primaryGreen, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: errorColor)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: GoogleFonts.poppins(fontSize: 14, color: textHint)),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceWhite, selectedItemColor: primaryGreen,
        unselectedItemColor: textHint, elevation: 8, type: BottomNavigationBarType.fixed),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryGreen, foregroundColor: surfaceWhite, elevation: 4),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: textPrimary,
        contentTextStyle: GoogleFonts.poppins(fontSize: 14, color: surfaceWhite),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        behavior: SnackBarBehavior.floating),
    );
  }

  static BoxDecoration get greenGradientDecoration => const BoxDecoration(
    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [primaryGreen, primaryGreenLight]));

  static BoxDecoration get cardDecoration => BoxDecoration(
    color: surfaceWhite, borderRadius: BorderRadius.circular(16),
    boxShadow: [BoxShadow(color: primaryGreen.withAlpha(20), blurRadius: 12, offset: const Offset(0, 4))]);

  static BoxDecoration get softCardDecoration => BoxDecoration(
    color: cardBackground, borderRadius: BorderRadius.circular(16),
    border: Border.all(color: accentGreen, width: 1));
}
