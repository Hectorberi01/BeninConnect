import 'package:beninconnect/features/events/di/events_providers.dart';
import 'package:beninconnect/features/posts/di/posts_providers.dart';
import 'package:beninconnect/features/search/domain/usecases/search_everything.dart';
import 'package:beninconnect/features/users/di/users_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final searchEverythingProvider = Provider(
  (ref) => SearchEverything(
    ref.watch(usersRepositoryProvider),
    ref.watch(postsRepositoryProvider),
    ref.watch(eventsRepositoryProvider),
  ),
);
