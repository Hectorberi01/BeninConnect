/// Écran ouvert par une notification.
enum NotificationTarget {
  none('None'),
  post('Post'),
  community('Community'),
  conversation('Conversation'),
  event('Event'),
  profile('Profile');

  const NotificationTarget(this.apiValue);

  final String apiValue;

  static NotificationTarget fromApi(Object? value) =>
      values.firstWhere((t) => t.apiValue == value, orElse: () => none);
}
