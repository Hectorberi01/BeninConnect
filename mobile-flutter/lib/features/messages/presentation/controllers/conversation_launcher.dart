import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/messages/di/messages_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Ouvre la discussion avec un membre ou avec l'équipe BéninConnect.
abstract final class ConversationLauncher {
  static Future<void> withMember(BuildContext context, WidgetRef ref, String userId, {bool replace = false}) =>
      _open(context, () => ref.read(startConversationProvider)(userId), replace: replace);

  static Future<void> support(BuildContext context, WidgetRef ref) =>
      _open(context, () => ref.read(openSupportProvider)());

  static Future<void> _open(BuildContext context, Future<String> Function() start, {bool replace = false}) async {
    try {
      final id = await start();
      if (!context.mounted) return;
      final route = AppRoutes.conversation(id);
      replace ? context.pushReplacement(route) : context.push(route);
    } catch (error) {
      AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
    }
  }
}
