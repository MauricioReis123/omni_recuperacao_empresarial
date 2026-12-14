import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Identidade Visual: Neon Luxuoso / Dark Premium / Corporate Intelligence
/// Espelhamento exato das cores, fontes e superfícies definidas em index.css e nos componentes TSX.
class OmniTheme {
  static const Color darkBg = Color(0xFF06080D);
  static const Color headerBg = Color(0xFF0A0E17);
  static const Color cardBg = Color(0xFF0B101A);
  static const Color stepperBg = Color(0xFF0C121D);
  static const Color darkSurface = Color(0xFF0E1420);
  static const Color inputBg = Color(0xFF121824);
  static const Color subtleSurface = Color(0xFF151F30);
  static const Color deepestBg = Color(0xFF080C14);

  static const Color neonPrimary = Color(0xFF00FFCC);
  static const Color neonHover = Color(0xFF1AFFD2);
  static const Color neonSecondary = Color(0xFF00B388);

  static const Color slateBorder = Color(0xFF1E293B);
  static const Color inputBorder = Color(0xFF334155);
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textDim = Color(0xFF64748B);

  static const Color emerald = Color(0xFF34D399);
  static const Color emeraldBg = Color(0xFF022C22);
  static const Color emeraldBorder = Color(0xFF065F46);

  static const Color amber = Color(0xFFFBBF24);
  static const Color amberBg = Color(0xFF451A03);
  static const Color amberBorder = Color(0xFF92400E);

  static const Color orange = Color(0xFFFB923C);
  static const Color orangeBg = Color(0xFF431407);
  static const Color orangeBorder = Color(0xFF9A3412);

  static const Color rose = Color(0xFFFB7185);
  static const Color roseBg = Color(0xFF4C0519);
  static const Color roseBorder = Color(0xFF9F1239);

  static const Color sky = Color(0xFF38BDF8);
  static const Color purple = Color(0xFFC084FC);
  static const Color indigo = Color(0xFF818CF8);

  static TextStyle heading({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w700,
    Color color = Colors.white,
    double? letterSpacing,
  }) {
    return GoogleFonts.outfit(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle body({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w400,
    Color color = textPrimary,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  static TextStyle mono({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w600,
    Color color = textPrimary,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static BoxDecoration cardDecoration({bool active = false, double radius = 12}) {
    return BoxDecoration(
      color: cardBg,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: active ? neonPrimary : slateBorder,
        width: active ? 1.5 : 1,
      ),
      boxShadow: active
          ? [
              BoxShadow(
                color: neonPrimary.withOpacity(0.16),
                blurRadius: 16,
                spreadRadius: 0,
              ),
            ]
          : null,
    );
  }

  static ThemeData buildTheme() {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      primaryColor: neonPrimary,
      colorScheme: const ColorScheme.dark(
        primary: neonPrimary,
        secondary: neonSecondary,
        surface: cardBg,
        onPrimary: darkBg,
        onSecondary: darkBg,
        onSurface: textPrimary,
      ),
      textTheme: baseTextTheme.apply(
        bodyColor: textPrimary,
        displayColor: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: headerBg,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerColor: slateBorder,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputBg,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        hintStyle: body(fontSize: 12, color: textDim),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: neonPrimary, width: 1.4),
        ),
      ),
    );
  }
}
