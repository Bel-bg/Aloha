/// Mesures relevées sur la maquette Figma « Aloha » (référence 440 × 956).
///
/// Les positions verticales sont exprimées en fraction de la hauteur d'écran,
/// les tailles et les polices en fraction de la largeur. Les constantes de
/// ligne de base ont été calées par comparaison pixel à pixel avec les captures
/// de la maquette (elles absorbent le positionnement du texte par Flutter).
abstract final class AlohaMetrics {
  // --- Mascottes (carrés PNG exportés de Figma, centrés horizontalement) ---
  static const double mascotFrameWidth = 0.8917;
  static const double formMascotTop = 0.0795;
  static const double splashMascotTop = 0.1370;
  static const double partyMascotWidth = 0.9741;
  static const double partyMascotTop = 0.1011;

  // --- Champs de formulaire ---
  static const double fieldLeft = 0.0750;
  static const double fieldRight = 0.9167;
  static const double underlineCenterY = 0.6303;
  static const double underlineThickness = 0.00455;
  static const double arrowDiameter = 0.0970;
  static const double arrowCenterX = 0.89375;
  static const double arrowCenterY = 0.6053;

  // Décalage du texte saisi par rapport à l'extrémité gauche du trait.
  static const double fieldPadX = 0.0162;
  static const double passwordPadX = 0.0005;

  // Tailles de police des champs (fraction de la largeur).
  static const double fieldFontSize = 0.07115;
  static const double emailFontSize = 0.05700;
  static const double passwordFontSize = 0.07891;

  // Lignes de base des textes de champs (fraction de la hauteur).
  static const double fieldBaselineY = 0.6203;
  static const double emailBaselineY = 0.6156;
  static const double passwordBaselineY = 0.6170;

  // --- Splash ---
  static const double logoFontSize = 0.1559;
  static const double logoBaselineY = 0.6928;

  // --- Scan du visage ---
  static const double scanImageWidth = 1.0;
  static const double scanImageAspect = 409 / 401;
  static const double scanImageTop = 0.0756;
  static const double scanTextFontSize = 0.08722;
  static const double scanTextBaselineY = 0.7480;

  // --- Succès / Mon Compte ---
  static const double accountButtonWidth = 0.6146;
  static const double accountButtonHeight = 0.1568;
  static const double accountButtonTop = 0.7723;
  static const double accountFontSize = 0.08698;
  static const double accountBaselineY = 0.8202;

  /// Ratio ascender / (ascender + descender) de Pangolin (937 / 1249).
  static const double pangolinBaselineRatio = 0.7502;

  /// Ratio ascender / (ascender + descender) de Pacifico (1303 / 1756).
  static const double pacificoBaselineRatio = 0.7420;
}
