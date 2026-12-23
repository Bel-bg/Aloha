import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/app_storage.dart';
import 'api_exception.dart';
import 'models.dart';

/// Client HTTP de l'API REST du backend Aloha (Laravel Sanctum).
///
/// L'instance [instance] est remplaçable dans les tests par une version
/// simulée.
class AlohaApi {
  AlohaApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl ?? defaultBaseUrl;

  static AlohaApi instance = AlohaApi();

  /// Backend en ligne par défaut. Surcharger avec `--dart-define=API_BASE_URL=...`
  /// pour utiliser un backend local.
  static const String productionBaseUrl = 'https://aloha-api.wasmer.app/api';

  static String get defaultBaseUrl {
    const defined = String.fromEnvironment('API_BASE_URL');
    if (defined.isNotEmpty) return defined;
    return productionBaseUrl;
  }

  final http.Client _client;
  final String baseUrl;

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (AppStorage.instance.token != null)
      'Authorization': 'Bearer ${AppStorage.instance.token}',
  };

  Future<AuthResult> register({
    required String matricule,
    required String nom,
    required String email,
    required String password,
  }) async {
    final data = await _send(
      'POST',
      '/register',
      body: {
        'matricule': matricule,
        'nom': nom,
        'email': email,
        'password': password,
        'password_confirmation': password,
        'device_id': AppStorage.instance.deviceId,
        'device_name': AppStorage.instance.deviceName,
      },
    );
    return AuthResult.fromData(data['data'] as Map<String, dynamic>);
  }

  Future<AuthResult> login({
    required String matricule,
    required String password,
  }) async {
    final data = await _send(
      'POST',
      '/login',
      body: {
        'matricule': matricule,
        'password': password,
        'device_id': AppStorage.instance.deviceId,
        'device_name': AppStorage.instance.deviceName,
      },
    );
    return AuthResult.fromData(data['data'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await _send('POST', '/logout');
    } catch (_) {
      // Le jeton est effacé localement même si le serveur ne répond pas.
    }
  }

  Future<StudentUser> me() async {
    final data = await _send('GET', '/me');
    return StudentUser.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// Enrôlement du visage : vecteur JSON + selfie en multipart.
  Future<StudentUser> enrollFace({
    required List<double> vector,
    required Uint8List photoBytes,
    required String filename,
  }) async {
    final uri = Uri.parse('$baseUrl/me/visage');
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll({
        'Accept': 'application/json',
        if (AppStorage.instance.token != null)
          'Authorization': 'Bearer ${AppStorage.instance.token}',
      })
      ..fields['vecteur'] = jsonEncode(vector)
      ..files.add(
        http.MultipartFile.fromBytes('photo', photoBytes, filename: filename),
      );

    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(
        const Duration(seconds: 30),
      );
      response = await http.Response.fromStream(streamed);
    } catch (_) {
      throw ApiException(
        message: 'Impossible de joindre le serveur. Vérifiez la connexion.',
        code: 'RESEAU',
      );
    }

    final data = _decode(response);
    final payload = data['data'] as Map<String, dynamic>;
    return StudentUser.fromJson(payload['user'] as Map<String, dynamic>);
  }

  Future<List<Seance>> seancesAujourdhui() async {
    final data = await _send('GET', '/seances/aujourdhui');
    final list = data['data'] as List? ?? const [];
    return list
        .map((e) => Seance.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<PointageItem>> historique() async {
    final data = await _send('GET', '/me/historique');
    final list = data['data'] as List? ?? const [];
    return list
        .map((e) => PointageItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Statistiques> statistiques() async {
    final data = await _send('GET', '/me/statistiques');
    return Statistiques.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<PointageResult> pointer({
    required String salleQr,
    required double latitude,
    required double longitude,
    required double precisionM,
    required bool positionSimulee,
    required List<double> vecteurVisage,
    required bool vivaciteOk,
  }) async {
    final data = await _send(
      'POST',
      '/pointages',
      body: {
        'salle_qr': salleQr,
        'latitude': latitude,
        'longitude': longitude,
        'precision_m': precisionM,
        'position_simulee': positionSimulee,
        'vecteur_visage': vecteurVisage,
        'vivacite_ok': vivaciteOk,
        'device_id': AppStorage.instance.deviceId,
      },
    );
    return PointageResult.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final http.Response response;
    try {
      switch (method) {
        case 'POST':
          response = await _client
              .post(uri, headers: _headers, body: jsonEncode(body ?? {}))
              .timeout(const Duration(seconds: 20));
        default:
          response = await _client
              .get(uri, headers: _headers)
              .timeout(const Duration(seconds: 20));
      }
    } catch (_) {
      throw ApiException(
        message: 'Impossible de joindre le serveur. Vérifiez la connexion.',
        code: 'RESEAU',
      );
    }
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    dynamic body;
    try {
      final text = utf8.decode(response.bodyBytes);
      body = text.isEmpty ? null : jsonDecode(text);
    } catch (_) {
      body = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body is Map<String, dynamic>) return body;
      return {'data': body};
    }

    if (body is Map<String, dynamic>) {
      final details = body['details'];
      final errors = body['errors'];
      throw ApiException(
        message: '${body['message'] ?? 'Erreur du serveur (${response.statusCode}).'}',
        code: body['code'] as String?,
        statusCode: response.statusCode,
        details: details is Map ? Map<String, dynamic>.from(details) : null,
        errors: errors is Map ? Map<String, dynamic>.from(errors) : null,
      );
    }

    throw ApiException(
      message: 'Erreur du serveur (${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }
}
