import 'package:material_ui/material_ui.dart';

import '../../../core/api/aloha_api.dart';
import '../../../core/layout/aloha_metrics.dart';
import '../../../core/session/user_session.dart';
import '../../../core/storage/app_storage.dart';
import '../../../core/widgets/mascot.dart';
import 'aloha_form_view.dart';

/// Connexion d'un étudiant déjà activé : saisie du matricule.
class LoginMatriculeScreen extends StatelessWidget {
  const LoginMatriculeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AlohaFormView(
      pose: MascotPose.jump,
      hint: 'matricule',
      fieldKey: Key('loginMatriculeField'),
      nextRoute: '/connexion/mot-de-passe',
      fontSizeFactor: AlohaMetrics.fieldFontSize,
      baselineFactor: AlohaMetrics.fieldBaselineY,
      fieldPadX: AlohaMetrics.fieldPadX,
      onValidated: saveMatricule,
      flowLabel: 'Connexion',
      stepLabel: 'Étape 1 sur 2 • Matricule',
      switchText: "Pas encore de compte ? S'inscrire",
      switchRoute: '/matricule',
    );
  }
}

/// Connexion d'un étudiant déjà activé : mot de passe, puis `POST /api/login`.
class LoginPasswordScreen extends StatelessWidget {
  const LoginPasswordScreen({super.key});

  Future<String?> _connecter(String password, BuildContext context) async {
    final matricule = UserSession.instance.matricule;
    if (matricule.isEmpty) {
      return "Revenez à l'écran précédent pour saisir votre matricule.";
    }
    final result = await AlohaApi.instance.login(
      matricule: matricule,
      password: password,
    );
    await AppStorage.instance.saveToken(result.token);
    // Le visage enrôlé sur cet appareil ne vaut que pour son compte.
    await AppStorage.instance.oublierVisageSiAutreCompte(
      result.user.matricule,
    );
    final session = UserSession.instance;
    session.applyUser(result.user);
    session.setFaceVector(AppStorage.instance.faceVector);
    if (context.mounted) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(session.routeApresConnexion, (route) => false);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AlohaFormView(
      pose: MascotPose.shy,
      hint: '*************',
      fieldKey: const Key('loginPasswordField'),
      fontSizeFactor: AlohaMetrics.passwordFontSize,
      baselineFactor: AlohaMetrics.passwordBaselineY,
      fieldPadX: AlohaMetrics.passwordPadX,
      obscureText: true,
      textInputAction: TextInputAction.done,
      onSubmit: _connecter,
      flowLabel: 'Connexion',
      stepLabel: 'Étape 2 sur 2 • Mot de passe',
      switchText: "Pas encore de compte ? S'inscrire",
      switchRoute: '/matricule',
    );
  }
}
