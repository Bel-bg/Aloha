import 'package:flutter/foundation.dart';

import '../api/models.dart';

/// Données de l'étudiant connecté, remplies pendant l'authentification puis
/// lues par l'accueil et les détails du cours.
class UserSession extends ChangeNotifier {
  UserSession._();

  /// Instance unique de l'application.
  static final UserSession instance = UserSession._();

  String matricule = '';
  String nom = '';
  String email = '';
  String statut = '';

  /// Signature du visage capturée à l'écran de scan (vecteur de luminance
  /// normalisé, 16 × 16 valeurs). Vide tant qu'aucune capture n'a eu lieu.
  List<double> faceVector = const <double>[];

  bool get estConnecte => matricule.isNotEmpty;
  bool get estActif => statut == 'actif';

  void setIdentity({
    String? matricule,
    String? nom,
    String? email,
    String? statut,
  }) {
    if (matricule != null) this.matricule = matricule;
    if (nom != null) this.nom = nom;
    if (email != null) this.email = email;
    if (statut != null) this.statut = statut;
    notifyListeners();
  }

  /// Recopie le profil renvoyé par l'API.
  void applyUser(StudentUser user) {
    matricule = user.matricule;
    nom = user.nom;
    email = user.email;
    statut = user.statut;
    notifyListeners();
  }

  void setFaceVector(List<double> vector) {
    faceVector = List<double>.unmodifiable(vector);
    notifyListeners();
  }

  /// Route d'accueil selon l'état du compte renvoyé par le serveur.
  String get routeApresConnexion {
    switch (statut) {
      case 'actif':
        return '/accueil';
      case 'en_attente':
        return '/compte';
      case 'visage_requis':
        return '/scan';
      default:
        return '/compte';
    }
  }

  void clear() {
    matricule = '';
    nom = '';
    email = '';
    statut = '';
    faceVector = const <double>[];
    notifyListeners();
  }
}

/// Raccourcis appelés par les écrans de l'authentification.
void saveMatricule(String value) =>
    UserSession.instance.setIdentity(matricule: value);

void saveNom(String value) => UserSession.instance.setIdentity(nom: value);

void saveEmail(String value) => UserSession.instance.setIdentity(email: value);
