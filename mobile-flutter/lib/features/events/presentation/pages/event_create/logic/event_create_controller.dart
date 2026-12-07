import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/events/data/presets/event_image_presets.dart';
import 'package:beninconnect/features/events/di/events_providers.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/entities/new_event.dart';
import 'package:beninconnect/features/events/domain/rules/event_form_rules.dart';
import 'package:beninconnect/features/events/presentation/pages/event_create/logic/event_create_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final eventCreateControllerProvider = NotifierProvider.autoDispose
    .family<EventCreateController, EventCreateState, String?>(EventCreateController.new);

/// Création d'un événement ; communityId : communauté proposée par défaut.
class EventCreateController extends Notifier<EventCreateState> {
  EventCreateController(this.communityId);

  final String? communityId;

  @override
  EventCreateState build() {
    final inAWeek = DateTime.now().add(const Duration(days: 7));
    return EventCreateState(
      startsAt: DateTime(inAWeek.year, inAWeek.month, inAWeek.day, 18),
      communityId: communityId,
      image: EventImagePresets.paths.firstOrNull,
    );
  }

  void setCategory(String category) => state = state.copyWith(category: category);

  void setCommunity(String? id) => state = state.copyWith(communityId: () => id);

  void setImage(String path) => state = state.copyWith(image: path);

  void setDate(DateTime day) => state = state.copyWith(
        startsAt: DateTime(day.year, day.month, day.day, state.startsAt.hour, state.startsAt.minute),
      );

  void setTime(int hour, int minute) {
    final d = state.startsAt;
    state = state.copyWith(startsAt: DateTime(d.year, d.month, d.day, hour, minute));
  }

  /// Événement créé, ou null si le formulaire est invalide ou refusé.
  Future<CommunityEvent?> submit({
    required String title,
    required String description,
    required String city,
    required String country,
    required String address,
    required String duration,
    required String capacity,
  }) async {
    if (state.isSubmitting) return null;
    final errors = EventFormRules.validate(
      title: title,
      description: description,
      category: state.category,
      city: city,
      address: address,
      startsAt: state.startsAt,
      duration: duration,
      capacity: capacity,
    );
    state = state.copyWith(
      errors: errors,
      formError: () => errors.isEmpty ? null : 'Corrigez les champs signalés.',
    );
    if (errors.isNotEmpty) return null;

    state = state.copyWith(isSubmitting: true);
    try {
      final start = state.startsAt;
      return await ref.read(createEventProvider)(
        NewEvent(
          title: title,
          description: description,
          category: state.category!,
          city: city,
          country: country,
          address: address,
          startsAt: start,
          endsAt: start.add(Duration(hours: int.parse(duration.trim()))),
          capacity: capacity.trim().isEmpty ? null : int.parse(capacity.trim()),
          communityId: state.communityId,
          imagePath: state.image,
        ),
      );
    } catch (error) {
      if (ref.mounted) state = state.copyWith(isSubmitting: false, formError: () => AppException.messageOf(error));
      return null;
    }
  }
}
