import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/events/data/models/community_event_model.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/entities/event_filter.dart';
import 'package:beninconnect/features/events/domain/entities/new_event.dart';
import 'package:beninconnect/features/events/domain/entities/participation_result.dart';

class EventsRemoteDataSource {
  EventsRemoteDataSource(this._api);

  final ApiClient _api;

  Future<List<CommunityEvent>> list(EventFilter f) async => CommunityEventModel.listFromJson(
        await _api.get('api/events', query: {
          'search': ?(f.search?.isEmpty ?? true ? null : f.search),
          'category': ?f.category,
          'city': ?f.city,
          'period': f.period.apiValue,
        }),
      );

  Future<CommunityEvent> get(String id) async =>
      CommunityEventModel.fromJson(await _api.get('api/events/$id') as Map<String, Object?>);

  Future<List<CommunityEvent>> ofCommunity(String communityId) async =>
      CommunityEventModel.listFromJson(await _api.get('api/communities/$communityId/events'));

  Future<List<String>> categories() async =>
      (await _api.get('api/events/categories') as List<Object?>).whereType<String>().toList();

  Future<List<String>> cities() async =>
      (await _api.get('api/events/cities') as List<Object?>).whereType<String>().toList();

  Future<CommunityEvent> create(NewEvent e) async =>
      CommunityEventModel.fromJson(await _api.post('api/events', body: CommunityEventModel.toJson(e)) as Map<String, Object?>);

  Future<ParticipationResult> toggle(String id) async {
    final json = await _api.post('api/events/$id/participation') as Map<String, Object?>;
    return ParticipationResult(
      isParticipating: json['isParticipating'] == true,
      event: CommunityEventModel.fromJson(json['event']! as Map<String, Object?>),
    );
  }
}
