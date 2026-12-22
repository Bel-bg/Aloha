import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

typedef AlohaStageBuilder = Widget Function(BuildContext context, Size size);

/// Dimensions de la maquette de référence (frame Figma « iPhone »).
const Size kAlohaDesignSize = Size(440, 956);

/// Plus grand rectangle au format de la maquette (440 / 956) qui tient dans
/// [viewport]. La scène est ainsi toujours dessinée avec les proportions de
/// la maquette, même dans une fenêtre de bureau carrée ou paysage.
Size alohaStageSize(Size viewport) {
  final scale = math.min(
    viewport.width / kAlohaDesignSize.width,
    viewport.height / kAlohaDesignSize.height,
  );
  return kAlohaDesignSize * scale;
}

/// Fond bleu plein écran des 7 écrans du bloc « onboarding » de la maquette.
///
/// Le contenu est positionné en fractions de la taille de la scène, comme dans
/// les frames Figma. La scène garde le ratio 440 × 956 et est centrée dans la
/// fenêtre ; le fond bleu remplit tout l'espace autour.
class AlohaScreenShell extends StatelessWidget {
  const AlohaScreenShell({super.key, required this.builder, this.onTap});

  final AlohaStageBuilder builder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.background,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stage = alohaStageSize(constraints.biggest);
              return Center(
                child: SizedBox(
                  width: stage.width,
                  height: stage.height,
                  child: builder(context, stage),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Positionne un carré centré horizontalement : les mascottes et le logo sont
/// exportés de Figma dans des carrés transparents de même taille.
Positioned alohaSquare({
  required Size canvas,
  required double widthFactor,
  required double topFactor,
  required Widget child,
}) {
  final side = canvas.width * widthFactor;
  return Positioned(
    left: (canvas.width - side) / 2,
    top: canvas.height * topFactor,
    width: side,
    height: side,
    child: child,
  );
}
