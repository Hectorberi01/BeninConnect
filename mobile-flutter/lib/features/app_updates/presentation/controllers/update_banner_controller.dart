import 'package:beninconnect/features/app_updates/di/app_updates_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final updateBannerControllerProvider =
    NotifierProvider<UpdateBannerController, String?>(UpdateBannerController.new);

/// Version dont le bandeau « mise à jour disponible » a été fermé (masqué jusqu'à la suivante).
class UpdateBannerController extends Notifier<String?> {
  @override
  String? build() => ref.read(appUpdatesRepositoryProvider).dismissedVersion();

  Future<void> dismiss(String version) async {
    state = version;
    await ref.read(appUpdatesRepositoryProvider).dismiss(version);
  }
}
