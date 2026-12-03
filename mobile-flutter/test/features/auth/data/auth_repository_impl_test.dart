import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/network/auth_token_holder.dart';
import 'package:beninconnect/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:beninconnect/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:beninconnect/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements AuthRemoteDataSource {}

class _MockLocal extends Mock implements AuthLocalDataSource {}

void main() {
  late _MockRemote remote;
  late _MockLocal local;
  late AuthTokenHolder tokenHolder;
  late AuthRepositoryImpl repository;

  final user = User(
    id: 'u1',
    firstName: 'Ada',
    lastName: 'Kossou',
    email: 'ada@example.com',
    profession: '',
    country: 'France',
    city: 'Lyon',
    originCity: '',
    bio: '',
    interests: const [],
    avatarColor: '#087F5B',
    avatarImage: null,
    coverImage: null,
    joinedAt: DateTime(2026),
    isEmailVerified: true,
    isOfficial: false,
  );

  setUpAll(() => registerFallbackValue(user));

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    tokenHolder = AuthTokenHolder();
    repository = AuthRepositoryImpl(remote, local, tokenHolder);
    when(() => local.cacheUser(any())).thenAnswer((_) async {});
    when(() => local.deleteToken()).thenAnswer((_) async {});
    when(() => local.deleteCachedUser()).thenAnswer((_) async {});
  });

  test('aucun jeton mémorisé : pas de session', () async {
    when(() => local.readToken()).thenAnswer((_) async => null);

    expect(await repository.restoreSession(), isNull);
    verifyNever(() => remote.me());
  });

  test('jeton valide : session restaurée et jeton activé', () async {
    when(() => local.readToken()).thenAnswer((_) async => 'jwt');
    when(() => remote.me()).thenAnswer((_) async => user);

    final session = await repository.restoreSession();

    expect(session?.user.id, 'u1');
    expect(tokenHolder.token, 'jwt');
  });

  test('jeton refusé : session effacée', () async {
    when(() => local.readToken()).thenAnswer((_) async => 'jwt');
    when(() => remote.me()).thenThrow(const AppException('expiré', statusCode: 401));

    expect(await repository.restoreSession(), isNull);
    expect(tokenHolder.token, isNull);
    verify(() => local.deleteToken()).called(1);
  });

  test('hors ligne : dernier profil connu', () async {
    when(() => local.readToken()).thenAnswer((_) async => 'jwt');
    when(() => remote.me()).thenThrow(const AppException('hors ligne'));
    when(() => local.readCachedUser()).thenReturn(user);

    final session = await repository.restoreSession();

    expect(session?.user.email, 'ada@example.com');
    verifyNever(() => local.deleteToken());
  });
}
