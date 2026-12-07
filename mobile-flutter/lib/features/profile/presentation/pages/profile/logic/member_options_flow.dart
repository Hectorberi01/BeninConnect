import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/features/moderation/domain/entities/report_target.dart';
import 'package:beninconnect/features/moderation/presentation/controllers/moderation_flows.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _MemberOption { report, block, unblock }

/// Menu ⋯ du profil d'un autre membre : signaler, bloquer ou débloquer.
abstract final class MemberOptionsFlow {
  /// Nouvel état de blocage, ou null s'il n'a pas changé.
  static Future<bool?> open(BuildContext context, WidgetRef ref, User member, {required bool isBlocked}) async {
    final name = member.displayName;
    final option = await ActionSheet.show<_MemberOption>(
      context,
      title: name,
      actions: [
        const SheetAction(
          value: _MemberOption.report,
          label: 'Signaler ce membre',
          icon: Icons.flag_outlined,
          destructive: true,
        ),
        if (isBlocked)
          SheetAction(value: _MemberOption.unblock, label: 'Débloquer $name', icon: Icons.person_add_alt)
        else
          SheetAction(value: _MemberOption.block, label: 'Bloquer $name', icon: Icons.block, destructive: true),
      ],
    );
    if (option == null || !context.mounted) return null;
    switch (option) {
      case _MemberOption.report:
        await ModerationFlows.report(context, ref, ReportTarget.user, member.id);
        return null;
      case _MemberOption.block:
        return await ModerationFlows.block(context, ref, member) ? true : null;
      case _MemberOption.unblock:
        return await ModerationFlows.unblock(context, ref, member) ? false : null;
    }
  }
}
