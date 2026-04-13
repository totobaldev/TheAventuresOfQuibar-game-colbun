import 'package:flutter/material.dart';

/// Tema de la aplicación con paleta extraída de los logos
class AppTheme {
  // Paleta de colores 'Misterios' (Light)
  static const Color primaryYellow = Color(0xFFFFD700); // Dorado místico
  static const Color secondaryYellow = Color(0xFFFFE57F); // Brillo dorado
  static const Color darkYellow = Color(0xFFC6A700); // Oro antiguo
  static const Color backgroundColor = Color(0xFFFAFAFA); // Blanco humo (Light)
  static const Color darkBlue = Color(0xFF1A1A2E); // Azul noche (para contrastes)
  static const Color deepBlue = Color(0xFFFFFFFF); // Blanco puro para fondo
  static const Color textDark = Color(0xFF333333); // Texto oscuro
  static const Color textLight = Color(0xFF757575); // Texto gris medio
  static const Color accentOrange = Color(0xFFFF9800); // Ámbar brillante
  static const Color successGreen = Color(0xFF4DB6AC); // Turquesa místico
  static const Color cardColor = Color(0xFFFFFFFF); // Blanco para tarjetas
  static const Color arOverlay = Color(0x99FFFFFF); // Overlay claro

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryYellow,
      scaffoldBackgroundColor: deepBlue,
      cardColor: cardColor,
      colorScheme: const ColorScheme.light(
        primary: primaryYellow,
        secondary: secondaryYellow,
        surface: cardColor,
        onPrimary: darkBlue, // Texto oscuro sobre dorado
        onSecondary: darkBlue,
        error: accentOrange,
        onSurface: textDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: darkBlue),
        titleTextStyle: TextStyle(
          color: darkBlue,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: darkBlue,
        ),
        displayMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: darkBlue,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: textDark,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: textDark,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryYellow,
          foregroundColor: darkBlue,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
      ),
    );
  }
}
