import 'package:material_ui/material_ui.dart';

import '../../../core/layout/aloha_metrics.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/aloha_screen_shell.dart';
import '../../../core/widgets/mascot.dart';
import '../../../superwall_setup.dart';

/// Écran « Success » : la mascotte avec son sifflet et le bouton « Mon Compte ».
class AccountSuccessScreen extends StatelessWidget {
  const AccountSuccessScreen({super.key});

  void _goToAccount(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil('/accueil', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AlohaScreenShell(
      builder: (context, canvas) {
        final w = canvas.width;
        final h = canvas.height;
        final buttonWidth = w * AlohaMetrics.accountButtonWidth;
        final buttonHeight = w * AlohaMetrics.accountButtonHeight;
        final buttonTop = h * AlohaMetrics.accountButtonTop;
        final fontSize = w * AlohaMetrics.accountFontSize;
        final textTop =
            h * AlohaMetrics.accountBaselineY -
            buttonTop -
            AlohaMetrics.pangolinBaselineRatio * fontSize;

        return Stack(
          children: [
            Positioned(
              top: h * 0.03,
              right: w * 0.04,
              child: const SuperwallUpgradeButton(),
            ),
            alohaSquare(
              canvas: canvas,
              widthFactor: AlohaMetrics.partyMascotWidth,
              topFactor: AlohaMetrics.partyMascotTop,
              child: const Mascot(pose: MascotPose.party),
            ),
            Positioned(
              left: (w - buttonWidth) / 2,
              top: buttonTop,
              width: buttonWidth,
              height: buttonHeight,
              child: Material(
                color: AppColors.ink,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const Key('monCompteButton'),
                  onTap: () => _goToAccount(context),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: textTop,
                        child: Text(
                          'Mon Compte',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Pangolin',
                            fontSize: fontSize,
                            height: 1.0,
                            color: AppColors.cream,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
