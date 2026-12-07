import 'package:beninconnect/features/users/di/users_providers.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Membres trouvés pour une recherche (suggestions de mention).
final userSearchProvider = FutureProvider.autoDispose.family<List<User>, String>(
  (ref, query) => ref.watch(searchUsersProvider)(query),
);
