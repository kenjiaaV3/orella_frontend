import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryPink = Color(0xFFE89AB5);
  static const Color darkPink = Color(0xFFC96F91);
  static const Color lightPink = Color(0xFFFFF0F5);
  static const Color background = Color(0xFFFFFAFC);
  static const Color darkText = Color(0xFF49343D);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPink,
        primary: primaryPink,
        secondary: darkPink,
        surface: Colors.white,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: darkText,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }
}
