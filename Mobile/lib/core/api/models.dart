/// Modèles des réponses de l'API du backend Aloha.
library;

class StudentUser {
  const StudentUser({
    required this.matricule,
    required this.nom,
    required this.email,
    required this.statut,
  });

  factory StudentUser.fromJson(Map<String, dynamic> json) => StudentUser(
    matricule: '${json['matricule'] ?? ''}',
    nom: '${json['nom'] ?? ''}',
    email: '${json['email'] ?? ''}',
    statut: '${json['statut'] ?? ''}',
  );

  final String matricule;
  final String nom;
  final String email;
  final String statut;
}

class AuthResult {
  const AuthResult({required this.user, required this.token});

  factory AuthResult.fromData(Map<String, dynamic> data) => AuthResult(
    user: StudentUser.fromJson(data['user'] as Map<String, dynamic>),
    token: '${data['token']}',
  );

  final StudentUser user;
  final String token;
}

/// Créneau du jour renvoyé par `GET /api/seances/aujourdhui`.
class Seance {
  const Seance({
    required this.creneauId,
    required this.cours,
    required this.debut,
    required this.fin,
    required this.salle,
    this.pointageStatut,
    this.pointageHeure,
  });

  factory Seance.fromJson(Map<String, dynamic> json) {
    final pointage = json['pointage'];
    return Seance(
      creneauId: json['creneau_id'] as int? ?? 0,
      cours: '${json['cours'] ?? ''}',
      debut: '${json['debut'] ?? ''}',
      fin: '${json['fin'] ?? ''}',
      salle: '${json['salle'] ?? ''}',
      pointageStatut: pointage is Map ? '${pointage['statut']}' : null,
      pointageHeure: pointage is Map ? pointage['heure_arrivee'] as String? : null,
    );
  }

  final int creneauId;
  final String cours;
  final String debut;
  final String fin;
  final String salle;
  final String? pointageStatut;
  final String? pointageHeure;
}

/// Pointage de l'historique (`GET /api/me/historique`).
class PointageItem {
  const PointageItem({
    required this.id,
    required this.statut,
    required this.date,
    required this.heureArrivee,
    required this.cours,
    required this.debut,
    required this.fin,
  });

  factory PointageItem.fromJson(Map<String, dynamic> json) {
    final creneau = json['creneau'] as Map<String, dynamic>? ?? const {};
    return PointageItem(
      id: json['id'] as int? ?? 0,
      statut: '${json['statut'] ?? ''}',
      date: _parseDate(json['date']),
      heureArrivee: _parseDate(json['heure_arrivee']),
      cours: '${creneau['cours'] ?? ''}',
      debut: '${creneau['debut'] ?? ''}',
      fin: '${creneau['fin'] ?? ''}',
    );
  }

  final int id;
  final String statut;
  final DateTime? date;
  final DateTime? heureArrivee;
  final String cours;
  final String debut;
  final String fin;

  String get heureArriveeLabel {
    final heure = heureArrivee;
    if (heure == null) return '--:--';
    final local = heure.toLocal();
    return '${_deux(local.hour)}:${_deux(local.minute)}';
  }
}

class Statistiques {
  const Statistiques({
    required this.seancesAttendues,
    required this.presences,
    required this.retards,
    required this.aVerifier,
    required this.refuses,
    required this.absences,
    required this.tauxPresence,
    required this.tauxAbsence,
  });

  factory Statistiques.fromJson(Map<String, dynamic> json) => Statistiques(
    seancesAttendues: json['seances_attendues'] as int? ?? 0,
    presences: json['presences'] as int? ?? 0,
    retards: json['retards'] as int? ?? 0,
    aVerifier: json['a_verifier'] as int? ?? 0,
    refuses: json['refuses'] as int? ?? 0,
    absences: json['absences'] as int? ?? 0,
    tauxPresence: (json['taux_presence'] as num? ?? 0).toDouble(),
    tauxAbsence: (json['taux_absence'] as num? ?? 0).toDouble(),
  );

  final int seancesAttendues;
  final int presences;
  final int retards;
  final int aVerifier;
  final int refuses;
  final int absences;
  final double tauxPresence;
  final double tauxAbsence;
}

/// Pointage accepté par le serveur (`POST /api/pointages`).
class PointageResult {
  const PointageResult({
    required this.id,
    required this.statut,
    required this.heureArrivee,
    required this.cours,
    required this.debut,
    required this.fin,
  });

  factory PointageResult.fromJson(Map<String, dynamic> json) {
    final creneau = json['creneau'] as Map<String, dynamic>? ?? const {};
    return PointageResult(
      id: json['id'] as int? ?? 0,
      statut: '${json['statut'] ?? ''}',
      heureArrivee: _parseDate(json['heure_arrivee']),
      cours: '${creneau['cours'] ?? ''}',
      debut: '${creneau['debut'] ?? ''}',
      fin: '${creneau['fin'] ?? ''}',
    );
  }

  final int id;
  final String statut;
  final DateTime? heureArrivee;
  final String cours;
  final String debut;
  final String fin;

  String get heureLabel {
    final heure = heureArrivee;
    if (heure == null) return '';
    final local = heure.toLocal();
    return '${_deux(local.hour)}:${_deux(local.minute)}';
  }
}

/// Libellé français d'un statut de pointage.
String libelleStatut(String? statut) {
  switch (statut) {
    case 'a_l_heure':
      return 'Présent';
    case 'en_retard':
      return 'Retard';
    case 'a_verifier':
      return 'À vérifier';
    case 'refuse':
      return 'Refusé';
    default:
      return 'Absent';
  }
}

/// Statut du compte étudiant lisible.
String libelleStatutCompte(String statut) {
  switch (statut) {
    case 'importe':
      return "Compte importé par l'enseignant";
    case 'visage_requis':
      return 'Enrôlement du visage requis';
    case 'en_attente':
      return "Compte en attente de validation par l'enseignant";
    case 'actif':
      return 'Compte actif';
    case 'refuse':
      return 'Compte refusé';
    case 'suspendu':
      return 'Compte suspendu';
    default:
      return statut;
  }
}

DateTime? _parseDate(Object? value) {
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}

String _deux(int n) => n.toString().padLeft(2, '0');
