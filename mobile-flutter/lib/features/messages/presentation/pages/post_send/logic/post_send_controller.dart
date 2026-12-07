import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/messages/di/messages_providers.dart';
import 'package:beninconnect/features/messages/presentation/pages/post_send/logic/post_send_state.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final postSendControllerProvider =
    NotifierProvider.autoDispose.family<PostSendController, PostSendState, String>(PostSendController.new);

/// Envoi d'une publication en message privé, membre par membre.
class PostSendController extends Notifier<PostSendState> {
  PostSendController(this.postId);

  final String postId;

  @override
  PostSendState build() => const PostSendState();

  /// Null si un envoi est déjà en cours ou déjà fait.
  Future<ActionOutcome?> sendTo(String userId, String displayName, {String? note}) async {
    if (state.sendingTo != null || state.sentTo.contains(userId)) return null;
    state = PostSendState(sentTo: state.sentTo, sendingTo: userId);
    try {
      await ref.read(sendPostToMemberProvider)(userId, postId, note: note);
      if (ref.mounted) state = PostSendState(sentTo: {...state.sentTo, userId});
      return ActionOutcome.success('Envoyé à $displayName.');
    } catch (error) {
      if (ref.mounted) state = PostSendState(sentTo: state.sentTo);
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }
}
