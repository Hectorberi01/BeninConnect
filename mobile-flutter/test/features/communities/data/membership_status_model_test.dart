import 'package:beninconnect/features/communities/data/models/membership_status_model.dart';
import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lit le statut renvoyé par les actions d\'adhésion', () {
    expect(MembershipStatusModel.fromResponse({'status': 'Pending'}), MembershipStatus.pending);
    expect(MembershipStatusModel.fromResponse({'status': 'Member'}), MembershipStatus.member);
    expect(MembershipStatusModel.fromResponse(null), MembershipStatus.none);
  });
}
