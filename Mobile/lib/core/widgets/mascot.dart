import 'package:material_ui/material_ui.dart';

/// Les quatre poses de la mascotte exportées de la maquette Figma.
enum MascotPose { waving, jump, shy, party }

/// Mascotte de la maquette. Chaque image est un carré transparent dans lequel
/// la mascotte est déjà positionnée comme dans les frames Figma.
///
/// La pose « shy » (mains sur les yeux) est légèrement décalée dans son carré
/// d'export ; on la recale sur la maquette.
class Mascot extends StatelessWidget {
  const Mascot({super.key, required this.pose});

  final MascotPose pose;

  static const Map<MascotPose, String> _assets = {
    MascotPose.waving: 'assets/images/mascot_waving.png',
    MascotPose.jump: 'assets/images/mascot_jump.png',
    MascotPose.shy: 'assets/images/mascot_shy.png',
    MascotPose.party: 'assets/images/mascot_party.png',
  };

  /// (dx, dy) en fraction du côté du carré, et échelle.
  static const Map<MascotPose, (double, double, double)> _tweaks = {
    MascotPose.shy: (-0.0046, -0.0163, 0.992),
  };

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      _assets[pose]!,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    final tweak = _tweaks[pose];
    if (tweak == null) return image;
    final (dx, dy, scale) = tweak;
    return FractionalTranslation(
      translation: Offset(dx, dy),
      child: Transform.scale(scale: scale, child: image),
    );
  }
}
