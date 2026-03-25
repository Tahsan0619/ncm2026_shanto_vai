import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CricketColors {
  // Primary palette — deep cricket green & gold
  static const Color primaryGreen = Color(0xFF0A4D3C);
  static const Color primaryDark = Color(0xFF0D1B2A);
  static const Color accentGold = Color(0xFFD4AF37);
  static const Color accentOrange = Color(0xFFFF6B35);

  // Surface colors
  static const Color surface = Color(0xFF1B2838);
  static const Color surfaceLight = Color(0xFF243447);
  static const Color surfaceCard = Color(0xFF1E3044);
  static const Color surfaceDark = Color(0xFF0F1923);

  // Score & stats
  static const Color wicketRed = Color(0xFFE53935);
  static const Color boundaryBlue = Color(0xFF42A5F5);
  static const Color sixPurple = Color(0xFFAB47BC);
  static const Color dotGrey = Color(0xFF78909C);
  static const Color runGreen = Color(0xFF66BB6A);

  // Form colors
  static const Color formExcellent = Color(0xFF4CAF50);
  static const Color formGood = Color(0xFF8BC34A);
  static const Color formAverage = Color(0xFFFFC107);
  static const Color formPoor = Color(0xFFFF9800);
  static const Color formTerrible = Color(0xFFF44336);

  // Team colors
  static const Map<String, List<Color>> teamColors = {
    'MBC': [Color(0xFF004BA0), Color(0xFFFFD54F)], // Mumbai Blue Chargers
    'CKS': [Color(0xFFFFD600), Color(0xFF1B5E20)], // Chennai Kings
    'BRB': [Color(0xFFB71C1C), Color(0xFFFFD700)], // Bangalore Royal Blasters
    'KKR': [Color(0xFF4A148C), Color(0xFFFFD600)], // Kolkata Knight Riders
    'DHD': [Color(0xFFFF6D00), Color(0xFF000000)], // Delhi Daring Hawks
    'HPW': [Color(0xFFFF6F00), Color(0xFF000000)], // Hyderabad Power Warriors
    'RRJ': [Color(0xFFE91E63), Color(0xFF1565C0)], // Rajasthan Royal Jaguars
    'PCT': [Color(0xFFD32F2F), Color(0xFFFFFFFF)], // Punjab City Titans
    'LLS': [Color(0xFF00BCD4), Color(0xFF1A237E)], // Lucknow Lightning Strikers
    'GGK': [Color(0xFF2E7D32), Color(0xFFE65100)], // Gujarat Gladiator Kings
  };

  static Color teamPrimary(String shortName) =>
      teamColors[shortName]?.first ?? primaryGreen;

  static Color teamSecondary(String shortName) =>
      teamColors[shortName]?.last ?? accentGold;
}

class CricketTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: CricketColors.primaryDark,
      colorScheme: const ColorScheme.dark(
        primary: CricketColors.accentGold,
        secondary: CricketColors.accentOrange,
        surface: CricketColors.surface,
        error: CricketColors.wicketRed,
        onPrimary: CricketColors.primaryDark,
        onSecondary: Colors.white,
        onSurface: Colors.white,
      ),
      textTheme: GoogleFonts.rajdhaniTextTheme(
        const TextTheme(
          displayLarge: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 1.2),
          displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white),
          displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white),
          headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
          headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
          titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
          titleMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white),
          bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.white70),
          bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Colors.white70),
          bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.white54),
          labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: CricketColors.accentGold),
        ),
      ),
      cardTheme: CardThemeData(
        color: CricketColors.surfaceCard,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CricketColors.accentGold,
          foregroundColor: CricketColors.primaryDark,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.rajdhani(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CricketColors.accentGold,
          side: const BorderSide(color: CricketColors.accentGold, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: CricketColors.surfaceDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.rajdhani(
          fontSize: 22, fontWeight: FontWeight.w700, color: CricketColors.accentGold,
        ),
        iconTheme: const IconThemeData(color: CricketColors.accentGold),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: CricketColors.surfaceDark,
        selectedItemColor: CricketColors.accentGold,
        unselectedItemColor: Colors.white38,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      dividerTheme: const DividerThemeData(
        color: Colors.white12,
        thickness: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: CricketColors.surfaceLight,
        selectedColor: CricketColors.accentGold,
        labelStyle: GoogleFonts.rajdhani(fontSize: 13, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: CricketColors.accentGold,
        linearTrackColor: CricketColors.surfaceLight,
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: CricketColors.accentGold,
        inactiveTrackColor: CricketColors.surfaceLight,
        thumbColor: CricketColors.accentGold,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CricketColors.surfaceCard,
        contentTextStyle: GoogleFonts.rajdhani(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
