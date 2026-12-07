import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/jobs/data/models/job_offer_model.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_facets.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_filter.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_offer_summary.dart';
import 'package:beninconnect/features/jobs/domain/entities/job_page.dart';

class JobsRemoteDataSource {
  JobsRemoteDataSource(this._api);

  final ApiClient _api;

  static const pageSize = 20;

  Future<JobPage> search(JobFilter f, String? cursor) async => JobOfferModel.pageFromJson(
        await _api.get('api/jobs', query: {
          'q': ?(f.query?.isEmpty ?? true ? null : f.query),
          'country': ?f.country,
          'contract': ?f.contract?.apiValue,
          'remote': ?(f.remoteOnly ? 'true' : null),
          'cursor': ?cursor,
          'take': '$pageSize',
        }) as Map<String, Object?>,
      );

  Future<JobOffer> get(String id) async =>
      JobOfferModel.offerFromJson(await _api.get('api/jobs/$id') as Map<String, Object?>);

  Future<JobFacets> facets() async =>
      JobOfferModel.facetsFromJson(await _api.get('api/jobs/filters') as Map<String, Object?>);

  Future<List<JobOfferSummary>> favorites() async => JobOfferModel.summariesFromJson(await _api.get('api/jobs/favorites'));

  Future<void> setFavorite(String id, bool favorite) =>
      favorite ? _api.post('api/jobs/$id/favorite') : _api.delete('api/jobs/$id/favorite');

  Future<void> report(String id, String reason) => _api.post('api/jobs/$id/report', body: {'reason': reason});
}
