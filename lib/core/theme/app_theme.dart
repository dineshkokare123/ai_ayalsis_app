import 'package:flutter/material.dart';

/// Premium app theme with glassmorphism and modern design
class AppTheme {
  // Color Palette
  static const Color primaryDark = Color(0xFF1a1a2e);
  static const Color secondaryDark = Color(0xFF16213e);
  static const Color accentPurple = Color(0xFF9d4edd);
  static const Color accentBlue = Color(0xFF00d4ff);
  static const Color accentPink = Color(0xFFff006e);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [accentPurple, accentBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [accentPink, accentPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x33FFFFFF), Color(0x11FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Theme Data
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: accentPurple,
      scaffoldBackgroundColor: primaryDark,

      colorScheme: const ColorScheme.dark(
        primary: accentPurple,
        secondary: accentBlue,
        surface: secondaryDark,
        error: accentPink,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),

      cardTheme: CardThemeData(
        color: secondaryDark.withValues(alpha: 0.6),
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      iconTheme: const IconThemeData(color: Colors.white70, size: 24),

      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: -0.5,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        bodyLarge: TextStyle(fontSize: 16, color: Colors.white70),
        bodyMedium: TextStyle(fontSize: 14, color: Colors.white60),
      ),
    );
  }

  // Glass container decoration
  static BoxDecoration glassDecoration({
    double blur = 10,
    double opacity = 0.2,
    Color? borderColor,
  }) {
    return BoxDecoration(
      gradient: glassGradient,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: borderColor ?? Colors.white.withValues(alpha: 0.2),
        width: 1.5,
      ),
    );
  }

  // Animated gradient container
  static BoxDecoration gradientDecoration({
    required Gradient gradient,
    double radius = 20,
  }) {
    return BoxDecoration(
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: accentPurple.withValues(alpha: 0.3),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  // Neumorphic shadow
  static List<BoxShadow> neumorphicShadow({bool isPressed = false}) {
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.5),
        offset: isPressed ? const Offset(2, 2) : const Offset(5, 5),
        blurRadius: isPressed ? 5 : 15,
      ),
      BoxShadow(
        color: Colors.white.withValues(alpha: 0.05),
        offset: isPressed ? const Offset(-2, -2) : const Offset(-5, -5),
        blurRadius: isPressed ? 5 : 15,
      ),
    ];
  }
}
