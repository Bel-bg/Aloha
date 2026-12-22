import 'dart:ui' show Color;

/// Palette de la maquette Figma « Aloha » (écrans du bloc bleu).
abstract final class AppColors {
  static const Color background = Color(0xFF8CC3F5);
  static const Color ink = Color(0xFF1B3B64);
  static const Color cream = Color(0xFFFBF5E8);

  /// Texte « Scanne en cours... » de l'écran de scan : quasi noir dans Figma.
  static const Color scanText = Color(0xFF000000);
}
