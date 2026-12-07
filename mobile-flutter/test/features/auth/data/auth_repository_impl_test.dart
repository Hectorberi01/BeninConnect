import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/errors/review_redirect_exception.dart';
import 'package:beninconnect/core/network/api_endpoint.dart';
import 'package:beninconnect/core/network/auth_token_holder.dart';
import 'package:beninconnect/core/network/review_api.dart';
import 'package:beninconnect/features/auth/domain/entities/auth_session.dart';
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
  late ApiEndpoint endpoint;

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
    endpoint = ApiEndpoint();
    repository = AuthRepositoryImpl(remote, local, tokenHolder, endpoint);
    when(() => local.readReviewApi()).thenAnswer((_) async => null);
    when(() => local.saveReviewApi(any())).thenAnswer((_) async {});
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

  group('compte de revue', () {
    test('421 : l’appel est refait sur l’API de revue', () async {
      var calls = 0;
      when(() => remote.login(any(), any())).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw const ReviewRedirectException('https://review.monbenin.com', 'Revue');
        return AuthSession(token: 'jwt', user: user);
      });

      final session = await repository.login(email: ' Review@Example.com ', password: 'x');

      expect(session.token, 'jwt');
      expect(calls, 2);
      expect(endpoint.review?.url, 'https://review.monbenin.com');
      expect(endpoint.review?.email, 'review@example.com');
    });

    test('un autre email revient à l’API normale', () async {
      endpoint.useReview(const ReviewApi(url: 'https://review.monbenin.com', email: 'review@example.com'));
      when(() => remote.login(any(), any())).thenAnswer((_) async => AuthSession(token: 'jwt', user: user));

      await repository.login(email: 'ada@example.com', password: 'x');

      expect(endpoint.isReview, isFalse);
    });

    test('déconnexion : API normale et revue oubliée', () async {
      endpoint.useReview(const ReviewApi(url: 'https://review.monbenin.com', email: 'review@example.com'));

      await repository.clearSession();

      expect(endpoint.isReview, isFalse);
      verify(() => local.saveReviewApi(null)).called(1);
    });
  });
}
