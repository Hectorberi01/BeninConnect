import 'package:beninconnect/features/events/domain/rules/event_form_rules.dart';

/// État du formulaire de création d'événement.
class EventCreateState {
  const EventCreateState({
    required this.startsAt,
    this.category,
    this.communityId,
    this.image,
    this.isSubmitting = false,
    this.errors = const {},
    this.formError,
  });

  final DateTime startsAt;
  final String? category;
  final String? communityId;
  final String? image;
  final bool isSubmitting;
  final Map<EventFormField, String> errors;
  final String? formError;

  String? errorOf(EventFormField field) => errors[field];

  EventCreateState copyWith({
    DateTime? startsAt,
    String? category,
    String? Function()? communityId,
    String? image,
    bool? isSubmitting,
    Map<EventFormField, String>? errors,
    String? Function()? formError,
  }) {
    return EventCreateState(
      startsAt: startsAt ?? this.startsAt,
      category: category ?? this.category,
      communityId: communityId == null ? this.communityId : communityId(),
      image: image ?? this.image,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errors: errors ?? this.errors,
      formError: formError == null ? this.formError : formError(),
    );
  }
}
