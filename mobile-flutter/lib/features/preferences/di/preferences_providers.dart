import 'package:beninconnect/core/storage/storage_providers.dart';
import 'package:beninconnect/features/preferences/data/repositories/preferences_repository_impl.dart';
import 'package:beninconnect/features/preferences/domain/repositories/preferences_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => PreferencesRepositoryImpl(ref.watch(localKeyValueStoreProvider)),
);
