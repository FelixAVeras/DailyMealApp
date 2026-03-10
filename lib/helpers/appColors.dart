import 'package:flutter/material.dart';

/// Paleta de colores centralizada de DailyMeal
/// Tema: Earth Tones — orgánico, cálido, accesible
class AppColors {
  AppColors._(); // No instanciable

  // === COLORES BASE ===
  static const Color cream   = Color(0xFFFEFAE0); // Fondo principal
  static const Color dark    = Color(0xFF283618); // Texto principal
  static const Color moss    = Color(0xFF606C38); // Primario (AppBar, botones)
  static const Color tan     = Color(0xFFDDA15E); // Acento cálido
  static const Color brown   = Color(0xFFBC6C25); // Secundario (FAB, chips)

  // === VARIANTES SEMÁNTICAS ===
  static const Color background   = cream;
  static const Color surface      = Colors.white;
  static const Color primary      = moss;
  static const Color secondary    = brown;
  static const Color accent       = tan;
  static const Color textPrimary  = dark;
  static const Color textOnDark   = Colors.white;

  // === ESTADOS ===
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error   = Color(0xFFE53935);
  static const Color info    = Color(0xFF1976D2);

  // === GRISES NEUTROS ===
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey700 = Color(0xFF616161);

  // === TIPOS DE COMIDA — colores semánticos ===
  static const Map<String, Color> mealTypeColors = {
    'Desayuno'  : Color(0xFFFFF9C4), // amarillo suave
    'Almuerzo'  : Color(0xFFDCEDC8), // verde suave
    'Cena'      : Color(0xFFE8EAF6), // índigo suave
    'Merienda'  : Color(0xFFFFE0B2), // naranja suave
    'Snack'     : Color(0xFFF8BBD0), // rosa suave
  };

  static const Map<String, Color> mealTypeTextColors = {
    'Desayuno'  : Color(0xFFF9A825),
    'Almuerzo'  : Color(0xFF558B2F),
    'Cena'      : Color(0xFF283593),
    'Merienda'  : Color(0xFFE65100),
    'Snack'     : Color(0xFFC2185B),
  };
}