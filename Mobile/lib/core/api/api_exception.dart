/// Erreur renvoyée par l'API du backend Aloha.
///
/// Reprend le format du backend : `{ message, code, details, errors }`.
class ApiException implements Exception {
  ApiException({
    required this.message,
    this.code,
    this.statusCode,
    this.details,
    this.errors,
  });

  final String message;
  final String? code;
  final int? statusCode;
  final Map<String, dynamic>? details;
  final Map<String, dynamic>? errors;

  /// Message lisible : la première erreur de validation si elle existe.
  String get userMessage {
    final errors = this.errors;
    if (errors != null && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return '${first.first}';
      if (first != null) return '$first';
    }
    return message;
  }

  bool get estNonAutorise => statusCode == 401;

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}

/// Transforme une erreur quelconque en message lisible par l'étudiant.
String messageErreur(Object error) {
  if (error is ApiException) return error.userMessage;
  return 'Une erreur est survenue. Réessayez.';
}
