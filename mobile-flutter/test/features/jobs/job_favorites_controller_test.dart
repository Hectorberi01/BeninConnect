import 'package:beninconnect/features/jobs/di/jobs_providers.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_facets.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_filter.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_page.dart';
import 'package:beninconnect/features/jobs/domain/repositories/jobs_repository.dart';
import 'package:beninconnect/features/jobs/presentation/controllers/job_favorites_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'job_fixture.dart';

class _FakeRepository implements JobsRepository {
  bool fail = false;

  @override
  Future<void> setFavorite(String id, {required bool favorite}) async {
    if (fail) throw Exception('réseau');
  }

  @override
  Future<JobPage> search(JobFilter filter, {String? cursor}) => throw UnimplementedError();
  @override
  Future<JobOffer> getOffer(String id) => throw UnimplementedError();
  @override
  Future<JobFacets> getFacets() => throw UnimplementedError();
  @override
  Future<List<JobOfferSummary>> getFavorites() => throw UnimplementedError();
  @override
  Future<void> report(String id, String reason) => throw UnimplementedError();
}

void main() {
  late _FakeRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = _FakeRepository();
    container = ProviderContainer(overrides: [jobsRepositoryProvider.overrideWithValue(repository)]);
    addTearDown(container.dispose);
  });

  JobFavoritesController controller() => container.read(jobFavoritesControllerProvider.notifier);
  bool favorite(JobOfferSummary job) =>
      JobFavoritesController.isFavorite(job, container.read(jobFavoritesControllerProvider));

  test('ajoute puis retire des favoris', () async {
    final job = jobFixture();
    final added = await controller().toggle(job);
    expect(added.isSuccess, isTrue);
    expect(favorite(job), isTrue);

    await controller().toggle(job);
    expect(favorite(job), isFalse);
  });

  test("annule le changement si l'API refuse", () async {
    repository.fail = true;
    final job = jobFixture(isFavorite: true);
    final outcome = await controller().toggle(job);
    expect(outcome.isSuccess, isFalse);
    expect(favorite(job), isTrue);
  });
}
