import 'package:material_ui/material_ui.dart';

import '../api/aloha_api.dart';
import '../api/api_exception.dart';
import '../storage/app_storage.dart';
import 'user_session.dart';

/// Efface la session locale (jeton, visage, profil) puis ramène à l'écran
/// de démarrage.
Future<void> deconnecterLocalement(BuildContext context) async {
  await AppStorage.instance.clear();
  UserSession.instance.clear();
  if (!context.mounted) return;
  Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
}

/// Déconnexion complète : révoque le jeton côté serveur, puis efface la
/// session locale et revient au démarrage.
Future<void> seDeconnecter(BuildContext context) async {
  await AlohaApi.instance.logout();
  if (!context.mounted) return;
  await deconnecterLocalement(context);
}

/// Réaction commune des écrans aux erreurs d'authentification :
/// - 401 : jeton expiré ou révoqué → retour à l'écran de démarrage ;
/// - 403 `COMPTE_NON_ACTIF` : compte suspendu ou refusé → écran d'état du
///   compte, après rechargement du profil.
///
/// Renvoie `true` si l'erreur a été traitée (l'écran ne doit rien afficher).
Future<bool> gererErreurAuth(BuildContext context, ApiException e) async {
  if (e.estNonAutorise) {
    await deconnecterLocalement(context);
    return true;
  }
  if (e.code == 'COMPTE_NON_ACTIF') {
    try {
      final user = await AlohaApi.instance.me();
      UserSession.instance.applyUser(user);
    } catch (_) {
      // On affiche l'écran d'état avec le statut déjà connu.
    }
    if (!context.mounted) return true;
    Navigator.of(context).pushNamedAndRemoveUntil('/compte', (route) => false);
    return true;
  }
  return false;
}
