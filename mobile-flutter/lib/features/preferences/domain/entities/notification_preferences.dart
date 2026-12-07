/// Catégories de notifications choisies (réglage local, appliqué avec les notifications push).
class NotificationPreferences {
  const NotificationPreferences({
    this.social = true,
    this.communities = true,
    this.messages = true,
    this.events = true,
  });

  final bool social;
  final bool communities;
  final bool messages;
  final bool events;

  NotificationPreferences copyWith({bool? social, bool? communities, bool? messages, bool? events}) =>
      NotificationPreferences(
        social: social ?? this.social,
        communities: communities ?? this.communities,
        messages: messages ?? this.messages,
        events: events ?? this.events,
      );
}
