import 'package:beninconnect/features/jobs/data/models/job_offer_model.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_contract.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_filter.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_status.dart';
import 'package:beninconnect/features/jobs/domain/rules/job_texts.dart';
import 'package:beninconnect/features/jobs/presentation/pages/jobs/logic/job_list_merger.dart';
import 'package:flutter_test/flutter_test.dart';

import 'job_fixture.dart';

void main() {
  group('JobTexts', () {
    test('lieu : libellé, sinon nom du pays', () {
      expect(JobTexts.location(jobFixture()), 'Paris');
      expect(JobTexts.location(jobFixture(locationLabel: '', country: 'BJ')), 'Bénin');
      expect(JobTexts.location(jobFixture(locationLabel: '', country: 'ZZ')), 'ZZ');
    });

    test('contrat : libellé court de la source pour « Autre »', () {
      expect(JobTexts.contract(jobFixture()), JobContract.cdi.label);
      expect(JobTexts.contract(jobFixture(contract: JobContract.autre, contractLabel: 'Saisonnier')), 'Saisonnier');
      expect(
        JobTexts.contract(jobFixture(contract: JobContract.autre, contractLabel: 'x' * 30)),
        JobContract.autre.label,
      );
    });

    test('nom de la source sans la précision', () {
      expect(JobTexts.sourceName(jobFixture(sourceLabel: 'ReliefWeb · ONG')), 'ReliefWeb');
    });
  });

  group('JobFilter', () {
    test('vide par défaut, plus vide dès un critère', () {
      expect(const JobFilter().isEmpty, isTrue);
      expect(const JobFilter(query: '').isEmpty, isTrue);
      expect(const JobFilter().copyWith(remoteOnly: true).isEmpty, isFalse);
      expect(const JobFilter(country: 'FR').copyWith(country: () => null).isEmpty, isTrue);
    });
  });

  group('JobOfferModel', () {
    test('lit une page et ses valeurs inconnues', () {
      final page = JobOfferModel.pageFromJson({
        'items': [
          {'id': 'a', 'title': 'Comptable', 'contractType': 'Inconnu', 'status': 'Expired', 'isFavorite': true},
        ],
        'nextCursor': 'c2',
      });
      final job = page.items.single;
      expect(page.nextCursor, 'c2');
      expect(job.contractType, JobContract.autre);
      expect(job.status, JobStatus.expired);
      expect(job.isExpired, isTrue);
      expect(job.isFavorite, isTrue);
    });

    test('lit les compteurs des filtres', () {
      final facets = JobOfferModel.facetsFromJson({
        'total': 12,
        'countries': [
          {'label': 'FR', 'count': 10},
        ],
      });
      expect(facets.total, 12);
      expect(facets.countries.single.count, 10);
      expect(facets.contracts, isEmpty);
    });
  });

  test('JobListMerger ignore les doublons', () {
    final merged = JobListMerger.append([jobFixture(id: 'a')], [jobFixture(id: 'a'), jobFixture(id: 'b')]);
    expect(merged.map((j) => j.id), ['a', 'b']);
  });
}
