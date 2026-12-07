import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/errors/review_redirect_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Convertit les erreurs Dio (et ProblemDetails de l'API) en messages lisibles.
abstract final class ApiErrorMapper {
  static const _timeout =
      'Le serveur met trop de temps à répondre. Vérifiez votre connexion et réessayez.';
  static const _unreachable =
      'Impossible de joindre le serveur. Vérifiez votre connexion.';

  static AppException map(DioException error) {
    final response = error.response;
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        const AppException(_timeout),
      DioExceptionType.badResponse when response != null =>
        _fromResponse(response),
      _ => const AppException(_unreachable),
    };
  }

  static AppException _fromResponse(Response<dynamic> response) {
    final status = response.statusCode ?? 0;
    if (status == 421) {
      if (_reviewRedirect(response.data) case final url?) {
        return ReviewRedirectException(url, _problemDetail(response.data) ?? 'Compte de démonstration.');
      }
    }
    if (status == 401) {
      return const AppException(
        'Votre session a expiré. Reconnectez-vous.',
        statusCode: 401,
      );
    }
    if (status == 413) {
      return AppException('Le fichier est trop lourd.', statusCode: status);
    }
    if (status >= 500) {
      return AppException(
        'Le serveur a rencontré une erreur. Réessayez.',
        statusCode: status,
      );
    }
    return AppException(
      _problemDetail(response.data) ?? 'La requête a été refusée.',
      statusCode: status,
    );
  }

  /// API de revue en https (http accepté en développement).
  static String? _reviewRedirect(Object? data) {
    if (data is! Map) return null;
    final url = data['redirect'];
    if (url is! String) return null;
    final allowed = RegExp(r'^https://[^\s/]+').hasMatch(url) || (kDebugMode && url.startsWith('http://'));
    return allowed ? url.replaceAll(RegExp(r'/+$'), '') : null;
  }

  static String? _problemDetail(Object? data) {
    if (data is! Map) return null;
    final detail = data['detail'] ?? data['title'];
    return detail is String && detail.isNotEmpty ? detail : null;
  }
}
