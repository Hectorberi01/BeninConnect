import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';
import 'package:beninconnect/features/services/presentation/controllers/provider_favorites_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements ServicesRepository {
  bool fail = false;

  @override
  Future<void> setFavorite(String providerId, {required bool favorite}) async {
    if (fail) throw Exception('réseau');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late _FakeRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = _FakeRepository();
    container = ProviderContainer(overrides: [servicesRepositoryProvider.overrideWithValue(repository)]);
    addTearDown(container.dispose);
  });

  ProviderFavoritesController controller() => container.read(providerFavoritesControllerProvider.notifier);
  bool favorite(String id, bool initial) =>
      ProviderFavoritesController.isFavorite(id, initial, container.read(providerFavoritesControllerProvider));

  test('ajoute puis retire', () async {
    expect((await controller().toggle('p1', initial: false)).isSuccess, isTrue);
    expect(favorite('p1', false), isTrue);
    await controller().toggle('p1', initial: false);
    expect(favorite('p1', false), isFalse);
  });

  test("annulé si l'API refuse", () async {
    repository.fail = true;
    expect((await controller().toggle('p1', initial: true)).isSuccess, isFalse);
    expect(favorite('p1', true), isTrue);
  });
}
