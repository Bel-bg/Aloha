import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stockage local de l'app : jeton Sanctum, identifiant de l'appareil et
/// vecteur du visage enrôlé.
class AppStorage {
  AppStorage._();

  static final AppStorage instance = AppStorage._();

  String? token;
  String deviceId = '';
  List<double> faceVector = const <double>[];

  /// Matricule de l'étudiant à qui appartient [faceVector].
  String faceVectorMatricule = '';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('aloha_token');
    const fixedDeviceId = String.fromEnvironment('DEVICE_ID');
    if (fixedDeviceId.isNotEmpty) {
      // Identifiant d'appareil imposé (développement, compte de démo).
      deviceId = fixedDeviceId;
    } else {
      deviceId = prefs.getString('aloha_device_id') ?? '';
      if (deviceId.isEmpty) {
        deviceId = _nouveauDeviceId();
        await prefs.setString('aloha_device_id', deviceId);
      }
    }
    faceVectorMatricule = prefs.getString('aloha_face_vector_matricule') ?? '';
    final vector = prefs.getString('aloha_face_vector');
    faceVector = const <double>[];
    if (vector != null && vector.isNotEmpty) {
      try {
        faceVector = (jsonDecode(vector) as List)
            .map((e) => (e as num).toDouble())
            .toList();
      } catch (_) {
        faceVector = const <double>[];
      }
    }
  }

  Future<void> saveToken(String? value) async {
    token = value;
    final prefs = await SharedPreferences.getInstance();
    if (value == null) {
      await prefs.remove('aloha_token');
    } else {
      await prefs.setString('aloha_token', value);
    }
  }

  Future<void> saveFaceVector(List<double> vector, {String? matricule}) async {
    faceVector = List<double>.unmodifiable(vector);
    if (matricule != null && matricule.isNotEmpty) {
      faceVectorMatricule = matricule;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('aloha_face_vector', jsonEncode(vector));
    if (faceVectorMatricule.isNotEmpty) {
      await prefs.setString(
        'aloha_face_vector_matricule',
        faceVectorMatricule,
      );
    }
  }

  /// Vecteur du visage s'il appartient bien à [matricule].
  ///
  /// Sans matricule enregistré (ancienne version de l'app), le vecteur est
  /// accepté : l'appareil n'était lié qu'à un seul compte.
  List<double> faceVectorPour(String matricule) {
    if (faceVector.isEmpty) return const <double>[];
    if (faceVectorMatricule.isNotEmpty && faceVectorMatricule != matricule) {
      return const <double>[];
    }
    return faceVector;
  }

  /// Oublie le vecteur local du visage s'il appartient à un autre compte.
  Future<void> oublierVisageSiAutreCompte(String matricule) async {
    if (faceVectorMatricule.isEmpty || faceVectorMatricule == matricule) {
      return;
    }
    faceVector = const <double>[];
    faceVectorMatricule = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('aloha_face_vector');
    await prefs.remove('aloha_face_vector_matricule');
  }

  Future<void> clear() async {
    await saveToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('aloha_face_vector');
    await prefs.remove('aloha_face_vector_matricule');
    faceVector = const <double>[];
    faceVectorMatricule = '';
  }

  String _nouveauDeviceId() {
    final random = Random.secure();
    final buffer = StringBuffer('aloha-');
    for (var i = 0; i < 16; i++) {
      buffer.write(random.nextInt(16).toRadixString(16));
    }
    return buffer.toString();
  }

  /// Nom d'appareil lisible envoyé à l'inscription et à la connexion.
  String get deviceName {
    if (kIsWeb) return 'Web';
    return 'Aloha ${defaultTargetPlatform.name}';
  }
}
