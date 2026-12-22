import 'package:material_ui/material_ui.dart';

import '../../../core/layout/aloha_metrics.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/aloha_screen_shell.dart';
import '../../../core/widgets/mascot.dart';

/// Écran de démarrage : la mascotte qui salue et le logo « aloha ».
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AlohaScreenShell(
      onTap: () => Navigator.of(context).pushNamed('/matricule'),
      builder: (context, canvas) {
        final w = canvas.width;
        final h = canvas.height;
        final logoSize = w * AlohaMetrics.logoFontSize;
        final logoTop =
            h * AlohaMetrics.logoBaselineY -
            AlohaMetrics.pacificoBaselineRatio * logoSize;

        return Stack(
          children: [
            alohaSquare(
              canvas: canvas,
              widthFactor: AlohaMetrics.mascotFrameWidth,
              topFactor: AlohaMetrics.splashMascotTop,
              child: const Mascot(pose: MascotPose.waving),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: logoTop,
              child: Text(
                'aloha',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Pacifico',
                  fontSize: logoSize,
                  height: 1.0,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
