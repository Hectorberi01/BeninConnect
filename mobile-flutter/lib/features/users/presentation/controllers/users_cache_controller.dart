import 'package:beninconnect/features/users/di/users_providers.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final usersCacheControllerProvider =
    NotifierProvider<UsersCacheController, Map<String, User>>(UsersCacheController.new);

/// Membres déjà résolus (mentions dans les textes), chargés à la demande.
class UsersCacheController extends Notifier<Map<String, User>> {
  final _loading = <String>{};

  @override
  Map<String, User> build() => const {};

  Future<void> ensure(Iterable<String> ids) async {
    final missing = ids.where((id) => !state.containsKey(id) && !_loading.contains(id)).toSet();
    if (missing.isEmpty) return;
    _loading.addAll(missing);
    try {
      final users = await ref.read(getUsersByIdsProvider)(missing);
      if (ref.mounted) state = {...state, ...users};
    } catch (_) {
      // Mention affichée en texte simple.
    } finally {
      _loading.removeAll(missing);
    }
  }
}
