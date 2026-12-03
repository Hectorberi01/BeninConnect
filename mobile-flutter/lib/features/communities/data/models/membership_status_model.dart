import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';

abstract final class MembershipStatusModel {
  static MembershipStatus fromJson(Object? value) => switch (value) {
        'Owner' => MembershipStatus.owner,
        'Member' => MembershipStatus.member,
        'Pending' => MembershipStatus.pending,
        _ => MembershipStatus.none,
      };

  /// Réponse { status } des actions d'adhésion.
  static MembershipStatus fromResponse(Object? json) =>
      fromJson(json is Map ? json['status'] : null);
}
