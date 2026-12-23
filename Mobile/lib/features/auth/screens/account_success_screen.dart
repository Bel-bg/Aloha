import 'package:material_ui/material_ui.dart';

import '../../../core/api/aloha_api.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/models.dart';
import '../../../core/layout/aloha_metrics.dart';
import '../../../core/session/auth_guard.dart';
import '../../../core/session/user_session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/aloha_screen_shell.dart';
import '../../../core/widgets/mascot.dart';
import '../../../superwall_setup.dart';

/// Écran « Success » : la mascotte avec son sifflet et le bouton « Mon Compte ».
///
/// Le bouton recharge `GET /api/me`. Si l'enseignant a validé le compte
/// (statut `actif`), l'accueil s'ouvre. Sinon, l'état du compte est affiché.
class AccountSuccessScreen extends StatefulWidget {
  const AccountSuccessScreen({super.key});

  @override
  State<AccountSuccessScreen> createState() => _AccountSuccessScreenState();
}

class _AccountSuccessScreenState extends State<AccountSuccessScreen> {
  bool _busy = false;

  Future<void> _goToAccount() async {
    if (_busy) return;
    setState(() => _busy = true);
    String? message;
    try {
      final user = await AlohaApi.instance.me();
      UserSession.instance.applyUser(user);
      if (user.statut == 'visage_requis') {
        if (mounted) {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/scan', (route) => false);
        }
        return;
      }
      if (user.statut == 'actif') {
        if (mounted) {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/accueil', (route) => false);
        }
        return;
      }
      message = user.statut == 'en_attente'
          ? "Compte en attente de validation par l'enseignant."
          : libelleStatutCompte(user.statut);
    } on ApiException catch (e) {
      if (e.estNonAutorise) {
        if (mounted) await deconnecterLocalement(context);
        return;
      }
      message = e.code == 'COMPTE_NON_ACTIF'
          ? "Compte en attente de validation par l'enseignant."
          : e.userMessage;
    } catch (_) {
      message = 'Impossible de vérifier le compte. Réessayez.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.ink,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _seDeconnecter() async {
    if (_busy) return;
    setState(() => _busy = true);
    await seDeconnecter(context);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return AlohaScreenShell(
      builder: (context, canvas) {
        final statut = UserSession.instance.statut;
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
            if (statut.isNotEmpty && statut != 'actif')
              Positioned(
                left: w * 0.1,
                right: w * 0.1,
                top: h * 0.70,
                child: Text(
                  libelleStatutCompte(statut),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Pangolin',
                    fontSize: 14,
                    color: AppColors.ink,
                  ),
                ),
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
                  onTap: _busy ? null : _goToAccount,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (_busy)
                        const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.cream,
                            ),
                          ),
                        )
                      else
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
            Positioned(
              left: 0,
              right: 0,
              bottom: h * 0.05,
              child: Center(
                child: TextButton(
                  key: const Key('logoutButton'),
                  onPressed: _busy ? null : _seDeconnecter,
                  child: const Text(
                    'Se déconnecter',
                    style: TextStyle(
                      fontFamily: 'Pangolin',
                      fontSize: 16,
                      color: AppColors.ink,
                    ),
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
