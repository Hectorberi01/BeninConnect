/// Confidentialité, appliquée par le serveur.
class PrivacySettings {
  const PrivacySettings({required this.privateProfile, required this.showCity, required this.allowMessages});

  /// Bio, profession, villes et centres d'intérêt réservés aux contacts.
  final bool privateProfile;
  final bool showCity;

  /// false : personne ne peut ouvrir de nouvelle discussion.
  final bool allowMessages;

  PrivacySettings copyWith({bool? privateProfile, bool? showCity, bool? allowMessages}) => PrivacySettings(
        privateProfile: privateProfile ?? this.privateProfile,
        showCity: showCity ?? this.showCity,
        allowMessages: allowMessages ?? this.allowMessages,
      );
}
