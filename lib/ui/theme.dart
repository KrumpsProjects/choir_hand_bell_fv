import 'package:flutter/material.dart';

class HandbellTheme {
  static const Color headerSlateBlue = Color(0xFF336B9B);
  static const Color royalNavyBackground = Color(0xFF133C63);
  static const Color cardSurfaceBlue = Color(0xFF1A4773);
  static const Color cardBorderBlue = Color(0xFF2B5B8C);

  static const Color goldAccent = Color(0xFFE5C158);
  static const Color goldBright = Color(0xFFF3D068);
  
  static const Color parchmentBackground = Color(0xFFF5EEDB);
  static const Color parchmentBorder = Color(0xFFD6C8A5);

  static const Color sideCyan = Color(0xFF00E5FF);
  static const Color forwardGreen = Color(0xFF4CAF50);
  static const Color backwardRed = Color(0xFFFF5252);

  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: royalNavyBackground,
      colorScheme: const ColorScheme.dark(
        primary: goldAccent,
        secondary: goldBright,
        surface: cardSurfaceBlue,
      ),
      cardTheme: CardThemeData(
        color: cardSurfaceBlue,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: cardBorderBlue, width: 1.2),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: headerSlateBlue,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }

  static TextStyle get scriptHeaderStyle {
    return const TextStyle(
      fontFamily: 'EuphoriaScript',
      fontSize: 38,
      fontWeight: FontWeight.bold,
      color: Color(0xFF111111),
      letterSpacing: 0.5,
    );
  }

  static TextStyle get scriptSectionStyle {
    return const TextStyle(
      fontFamily: 'EuphoriaScript',
      fontSize: 26,
      fontWeight: FontWeight.normal,
      color: Colors.white,
    );
  }

  static TextStyle get scriptInstructionStyle {
    return const TextStyle(
      fontFamily: 'EuphoriaScript',
      fontSize: 21,
      fontStyle: FontStyle.italic,
      color: goldBright,
    );
  }
}
