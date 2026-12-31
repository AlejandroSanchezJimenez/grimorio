import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta y tema medieval/pergamino inspirado en las fichas de Volkrum.
class AppColors {
  AppColors._();

  // Fondos de pergamino
  static const Color parchmentBg = Color(0xFFEFE6D2);
  static const Color parchmentLight = Color(0xFFF7F1E3);
  static const Color parchmentDark = Color(0xFFE3D5B8);
  static const Color parchmentBorder = Color(0xFFC5B08B);

  // Tintas
  static const Color inkDark = Color(0xFF2B2118);
  static const Color inkMuted = Color(0xFF5E4B3B);
  static const Color inkFaint = Color(0xFF8A7560);

  // Acentos cuero, lacre y bronce
  static const Color terracotta = Color(0xFF7A3B2E);
  static const Color terracottaDark = Color(0xFF59281E);
  static const Color crimsonWax = Color(0xFF8C2D25);
  static const Color goldBronze = Color(0xFFB38B45);
  static const Color goldLight = Color(0xFFD6B575);

  // Estados de juego
  static const Color hpGreen = Color(0xFF3E6B48);
  static const Color corruptionPurple = Color(0xFF5B3156);
  static const Color lockedBlueGrey = Color(0xFF4F5D6B);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.loraTextTheme();
    final displayFont = GoogleFonts.cinzel();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.parchmentBg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.terracotta,
        onPrimary: AppColors.parchmentLight,
        secondary: AppColors.goldBronze,
        onSecondary: AppColors.inkDark,
        tertiary: AppColors.crimsonWax,
        surface: AppColors.parchmentLight,
        onSurface: AppColors.inkDark,
        error: AppColors.crimsonWax,
        onError: AppColors.parchmentLight,
        outline: AppColors.parchmentBorder,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: displayFont.copyWith(
          color: AppColors.inkDark,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
        displayMedium: displayFont.copyWith(
          color: AppColors.inkDark,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
        headlineMedium: displayFont.copyWith(
          color: AppColors.terracottaDark,
          fontWeight: FontWeight.bold,
          fontSize: 22,
          letterSpacing: 0.8,
        ),
        titleLarge: displayFont.copyWith(
          color: AppColors.terracottaDark,
          fontWeight: FontWeight.w700,
          fontSize: 18,
          letterSpacing: 0.6,
        ),
        titleMedium: displayFont.copyWith(
          color: AppColors.inkDark,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          color: AppColors.inkDark,
          fontSize: 15,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: AppColors.inkDark,
          fontSize: 14,
        ),
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          color: AppColors.inkMuted,
          fontSize: 12,
        ),
        labelLarge: displayFont.copyWith(
          color: AppColors.parchmentLight,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.terracottaDark,
        foregroundColor: AppColors.parchmentLight,
        elevation: 2,
        centerTitle: false,
        titleTextStyle: displayFont.copyWith(
          color: AppColors.parchmentLight,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.parchmentLight,
        elevation: 2,
        shadowColor: AppColors.inkDark.withValues(alpha: 0.18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: AppColors.parchmentBorder, width: 1.2),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.parchmentBg.withValues(alpha: 0.7),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        labelStyle: const TextStyle(color: AppColors.inkMuted, fontSize: 13),
        hintStyle: const TextStyle(color: AppColors.inkFaint, fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.parchmentBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.parchmentBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.terracotta, width: 1.6),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: AppColors.parchmentBorder.withValues(alpha: 0.5),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.terracotta,
          foregroundColor: AppColors.parchmentLight,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: AppColors.goldBronze, width: 1),
          ),
          textStyle: displayFont.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.8,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.terracottaDark,
          side: const BorderSide(color: AppColors.terracotta, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: displayFont.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.parchmentDark,
        selectedColor: AppColors.terracotta,
        labelStyle: const TextStyle(color: AppColors.inkDark, fontSize: 12),
        secondaryLabelStyle: const TextStyle(
          color: AppColors.parchmentLight,
          fontSize: 12,
        ),
        side: const BorderSide(color: AppColors.parchmentBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.parchmentBorder,
        thickness: 1,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.parchmentLight,
        unselectedLabelColor: AppColors.parchmentDark.withValues(alpha: 0.85),
        indicatorColor: AppColors.goldLight,
        labelStyle: displayFont.copyWith(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
