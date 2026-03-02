import 'package:flutter/material.dart';

 

class AppColors {
  // Colores primarios
  static const Color primary = Color(0xFF8B5CF6);       // Morado principal
  static const Color primaryLight = Color(0xFFA78BFA);  // Morado claro
  static const Color primaryDark = Color(0xFF7C3AED);   // Morado oscuro

  // Colores secundarios
  static const Color secondary = Color(0xFFF472B6);     // Rosa/Pink
  static const Color secondaryLight = Color(0xFFF9A8D4);
  static const Color secondaryDark = Color(0xFFEC4899);

  // Colores de fondo
  static const Color backgroundDark = Color(0xFF0F0D1A);  // Fondo principal oscuro
  static const Color surfaceDark = Color(0xFF1A1625);     // Superficie/cards
  static const Color surfaceLight = Color(0xFF2D2640);    // Superficie más clara

  // Colores de texto
  static const Color textPrimary = Color(0xFFFFFFFF);     // Texto blanco
  static const Color textSecondary = Color(0xFF9CA3AF);   // Texto gris
  static const Color textMuted = Color(0xFF6B7280);       // Texto apagado

  // Colores de estado
  static const Color success = Color(0xFF22C55E);         // Verde éxito
  static const Color warning = Color(0xFFF59E0B);         // Amarillo advertencia
  static const Color error = Color(0xFFEF4444);           // Rojo error
  static const Color info = Color(0xFF3B82F6);            // Azul información

  // Gradientes predefinidos
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundDark, Color(0xFF1A1625)],
  );

  // No permitir instanciar esta clase
  AppColors._();
}