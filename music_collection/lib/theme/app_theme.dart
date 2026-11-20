
import 'package:flutter/material.dart';

class AppTheme {
  // Default theme colors
  static const Color purple = Color(0xFF8A4FFF);
  static const Color blue = Color(0xFF3478F6);
  static const Color green = Color(0xFF34B65A);
  static const Color orange = Color(0xFFFF9138);
  static const Color pink = Color(0xFFE34494);

  // Dark theme colors
  static const Color darkBackground = Color(0xFF0F0B1F);
  static const Color darkSurface = Color(0xFF1B1530);

  // Available accent colors
  static const Map<String, Color> accentColors = {
    'Purple': purple,
    'Blue': blue,
    'Green': green,
    'Orange': orange,
    'Pink': pink,
  };

  // Create a theme using the selected color and brightness
  static ThemeData createTheme({
    Color accentColor = purple,
    Brightness brightness = Brightness.dark,
  }) {
    final isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: accentColor,
      brightness: brightness,
    ).copyWith(
      primary: accentColor,
      surface: isDark ? darkSurface : Colors.white,
      onSurface: isDark ? Colors.white : const Color(0xFF181425),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
      isDark ? darkBackground : const Color(0xFFF7F5FC),

      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? darkBackground : Colors.white,
        foregroundColor:
        isDark ? Colors.white : const Color(0xFF181425),
        elevation: 0,
        centerTitle: true,
      ),

      cardTheme: CardThemeData(
        color: isDark ? darkSurface : Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? const Color(0xFF29213E)
            : const Color(0xFFF0EDF8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? darkSurface : Colors.white,
        indicatorColor: accentColor.withValues(alpha: 0.25),
      ),
    );
  }
}
