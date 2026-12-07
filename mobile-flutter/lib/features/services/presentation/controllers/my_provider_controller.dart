import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/entities/document_kind.dart';
import 'package:beninconnect/features/services/domain/entities/local_document.dart';
import 'package:beninconnect/features/services/domain/entities/my_provider.dart';
import 'package:beninconnect/features/services/domain/entities/offering_input.dart';
import 'package:beninconnect/features/services/domain/entities/provider_input.dart';
import 'package:beninconnect/features/services/domain/entities/provider_status.dart';
import 'package:beninconnect/features/services/domain/entities/service_hidden_reason.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final myProviderControllerProvider =
    AsyncNotifierProvider<MyProviderController, MyProvider?>(MyProviderController.new);

/// Mon profil prestataire (null : pas encore créé) et ses modifications.
class MyProviderController extends AsyncNotifier<MyProvider?> {
  @override
  Future<MyProvider?> build() {
    ref.watch(currentUserProvider.select((user) => user?.id));
    return ref.read(getMyProviderProvider)();
  }

  Future<ActionOutcome> save(ProviderInput input, {required bool qualificationDeclared}) => _run(() async {
        _set(await ref.read(saveMyProviderProvider)(input, qualificationDeclared: qualificationDeclared));
        return 'Profil enregistré.';
      });

  Future<ActionOutcome> submit() => _run(() async {
        final mine = await ref.read(submitMyProviderProvider)();
        _set(mine);
        return mine.status == ProviderStatus.active
            ? 'Votre profil est en ligne.'
            : 'Profil envoyé : notre équipe le vérifie, vous serez prévenu.';
      });

  /// id null : nouvelle offre.
  Future<ActionOutcome> saveOffering(String? id, OfferingInput input) => _run(() async {
        final offering = await ref.read(saveOfferingProvider)(id, input);
        await _reload();
        return offering.hiddenReason == ServiceHiddenReason.alertKeyword
            ? 'Offre enregistrée : elle sera vérifiée par notre équipe avant publication.'
            : 'Offre enregistrée.';
      });

  Future<ActionOutcome> deleteOffering(String id) => _run(() async {
        await ref.read(deleteOfferingProvider)(id);
        await _reload();
        return 'Offre supprimée.';
      });

  Future<ActionOutcome> uploadDocument(DocumentKind kind, LocalDocument file) => _run(() async {
        await ref.read(uploadProviderDocumentProvider)(kind, file);
        await _reload();
        return 'Justificatif envoyé : notre équipe le vérifie.';
      });

  Future<ActionOutcome> deleteDocument(String id) => _run(() async {
        await ref.read(deleteProviderDocumentProvider)(id);
        await _reload();
        return 'Justificatif retiré.';
      });

  Future<void> _reload() async => _set(await ref.read(getMyProviderProvider)());

  void _set(MyProvider? mine) {
    if (!ref.mounted) return;
    state = AsyncData(mine);
    if (mine != null) ref.invalidate(providerDetailProvider(mine.id));
  }

  Future<ActionOutcome> _run(Future<String> Function() action) async {
    try {
      return ActionOutcome.success(await action());
    } catch (error) {
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }
}
