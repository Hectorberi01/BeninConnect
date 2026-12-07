import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/features/services/presentation/pages/service_requests/logic/service_requests_provider.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Publication d'un avis, puis rechargement des demandes et des fiches.
abstract final class ReviewSender {
  static Future<ActionOutcome> send(WidgetRef ref, String requestId, {required int rating, String? comment}) async {
    try {
      await ref.read(reviewServiceProvider)(requestId, rating: rating, comment: comment);
      ref
        ..invalidate(serviceRequestsProvider)
        ..invalidate(providerDetailProvider);
      return const ActionOutcome.success('Merci pour votre avis !');
    } catch (error) {
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }
}
