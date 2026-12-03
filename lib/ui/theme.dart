import 'package:material_ui/material_ui.dart';

class HandbellTheme {
  static const Color darkBackground = Color(0xFF0B101D);
  static const Color cardSurface = Color(0xFF161C2E);
  static const Color cardBorder = Color(0xFF2A3450);
  
  static const Color goldAccent = Color(0xFFE5C158);
  static const Color goldBright = Color(0xFFFFE082);
  
  static const Color sideCyan = Color(0xFF00E5FF);
  static const Color forwardGreen = Color(0xFF4CAF50);
  static const Color backwardRed = Color(0xFFFF5252);

  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: goldAccent,
        secondary: goldBright,
        surface: cardSurface,
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: cardBorder, width: 1.5),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }

  static TextStyle get scriptHeaderStyle {
    return const TextStyle(
      fontFamily: 'EuphoriaScript',
      fontSize: 42,
      fontWeight: FontWeight.normal,
      color: goldAccent,
      shadows: [
        Shadow(
          blurRadius: 10.0,
          color: Color(0x99D4AF37),
          offset: Offset(0, 2),
        ),
      ],
    );
  }

  static TextStyle get scriptSubheaderStyle {
    return const TextStyle(
      fontFamily: 'EuphoriaScript',
      fontSize: 26,
      color: Colors.white70,
    );
  }
}
