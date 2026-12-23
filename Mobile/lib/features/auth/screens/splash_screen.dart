import 'package:material_ui/material_ui.dart';

import '../../../core/api/aloha_api.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/layout/aloha_metrics.dart';
import '../../../core/session/user_session.dart';
import '../../../core/storage/app_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/aloha_screen_shell.dart';
import '../../../core/widgets/mascot.dart';

/// Écran de démarrage : la mascotte qui salue et le logo « aloha ».
///
/// Si un jeton est enregistré, le profil est rechargé depuis `GET /api/me`
/// pour reprendre directement au bon écran selon le statut du compte.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? _destination;
  bool _jetonPresent = false;
  bool _chargement = false;

  @override
  void initState() {
    super.initState();
    _jetonPresent = AppStorage.instance.token != null;
    _chargement = _jetonPresent;
    _restaurerSession();
  }

  /// Un utilisateur déjà connecté (jeton expiré ou serveur injoignable) est
  /// envoyé vers la connexion, pas vers l'inscription.
  String get _routeAuToucher =>
      _destination ?? (_jetonPresent ? '/connexion' : '/matricule');

  Future<void> _restaurerSession() async {
    if (!_jetonPresent) return;
    try {
      final user = await AlohaApi.instance.me();
      if (!mounted) return;
      await AppStorage.instance.oublierVisageSiAutreCompte(user.matricule);
      final session = UserSession.instance
        ..applyUser(user)
        ..setFaceVector(AppStorage.instance.faceVector);
      if (!mounted) return;
      setState(() => _destination = session.routeApresConnexion);
    } on ApiException catch (e) {
      if (e.estNonAutorise) {
        await AppStorage.instance.clear();
        UserSession.instance.clear();
        if (mounted) setState(() => _destination = '/connexion');
      }
    } catch (_) {
      // Serveur injoignable : la saisie manuelle reste possible.
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlohaScreenShell(
      onTap: _chargement
          ? null
          : () => Navigator.of(context).pushNamed(_routeAuToucher),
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
            // Deux actions distinctes : créer un compte ou se connecter.
            Positioned(
              left: 0,
              right: 0,
              bottom: h * 0.05,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_chargement) ...[
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.ink,
                      ),
                    ),
                    SizedBox(height: w * 0.025),
                    Text(
                      'Chargement de votre compte...',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Pangolin',
                        fontSize: w * 0.04,
                        color: AppColors.ink,
                      ),
                    ),
                    SizedBox(height: w * 0.04),
                  ],
                  _SplashButton(
                    key: const Key('registerButton'),
                    label: 'Créer un compte',
                    width: w * 0.62,
                    height: w * 0.125,
                    fontSize: w * 0.048,
                    filled: true,
                    onTap: _chargement
                        ? null
                        : () => Navigator.of(context).pushNamed('/matricule'),
                  ),
                  SizedBox(height: w * 0.03),
                  _SplashButton(
                    key: const Key('loginButton'),
                    label: 'Se connecter',
                    width: w * 0.62,
                    height: w * 0.125,
                    fontSize: w * 0.048,
                    filled: false,
                    onTap: _chargement
                        ? null
                        : () => Navigator.of(context).pushNamed('/connexion'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Bouton arrondi du splash : plein pour l'action principale, contouré pour
/// l'action secondaire.
class _SplashButton extends StatelessWidget {
  const _SplashButton({
    super.key,
    required this.label,
    required this.width,
    required this.height,
    required this.fontSize,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final double width;
  final double height;
  final double fontSize;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: filled ? AppColors.ink : Colors.transparent,
        shape: StadiumBorder(
          side: filled
              ? BorderSide.none
              : const BorderSide(color: AppColors.ink, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Pangolin',
                fontSize: fontSize,
                height: 1.0,
                color: filled ? AppColors.cream : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
