import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/media/di/media_providers.dart';
import 'package:beninconnect/features/messages/data/datasources/messaging_remote_data_source.dart';
import 'package:beninconnect/features/messages/data/datasources/realtime/chat_hub_socket.dart';
import 'package:beninconnect/features/messages/data/repositories/attachment_picker_repository_impl.dart';
import 'package:beninconnect/features/messages/data/repositories/chat_realtime_repository_impl.dart';
import 'package:beninconnect/features/messages/data/repositories/messaging_repository_impl.dart';
import 'package:beninconnect/features/messages/data/repositories/voice_recorder_repository_impl.dart';
import 'package:beninconnect/features/messages/domain/repositories/attachment_picker_repository.dart';
import 'package:beninconnect/features/messages/domain/repositories/chat_realtime_repository.dart';
import 'package:beninconnect/features/messages/domain/repositories/messaging_repository.dart';
import 'package:beninconnect/features/messages/domain/repositories/voice_recorder_repository.dart';
import 'package:beninconnect/features/messages/domain/usecases/delete_conversation.dart';
import 'package:beninconnect/features/messages/domain/usecases/delete_message.dart';
import 'package:beninconnect/features/messages/domain/usecases/edit_message.dart';
import 'package:beninconnect/features/messages/domain/usecases/get_attachment_url.dart';
import 'package:beninconnect/features/messages/domain/usecases/get_conversation.dart';
import 'package:beninconnect/features/messages/domain/usecases/get_conversations.dart';
import 'package:beninconnect/features/messages/domain/usecases/get_messages.dart';
import 'package:beninconnect/features/messages/domain/usecases/mark_conversation_read.dart';
import 'package:beninconnect/features/messages/domain/usecases/open_support.dart';
import 'package:beninconnect/features/messages/domain/usecases/react_to_message.dart';
import 'package:beninconnect/features/messages/domain/usecases/send_attachment.dart';
import 'package:beninconnect/features/messages/domain/usecases/send_message.dart';
import 'package:beninconnect/features/messages/domain/usecases/send_post_to_member.dart';
import 'package:beninconnect/features/messages/domain/usecases/start_conversation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final messagingRepositoryProvider = Provider<MessagingRepository>(
  (ref) => MessagingRepositoryImpl(MessagingRemoteDataSource(ref.watch(apiClientProvider))),
);

final chatRealtimeRepositoryProvider = Provider<ChatRealtimeRepository>((ref) {
  final tokens = ref.watch(authTokenHolderProvider);
  final repository = ChatRealtimeRepositoryImpl(ChatHubSocket(baseUrl: () => ref.read(apiEndpointProvider).baseUrl, token: () => tokens.token));
  ref.onDispose(repository.dispose);
  return repository;
});

final attachmentPickerRepositoryProvider = Provider<AttachmentPickerRepository>(
  (ref) => AttachmentPickerRepositoryImpl(ref.watch(mediaPickerRepositoryProvider)),
);

/// Un enregistreur par écran de discussion.
final voiceRecorderRepositoryProvider = Provider.autoDispose<VoiceRecorderRepository>((ref) {
  final recorder = VoiceRecorderRepositoryImpl();
  ref.onDispose(recorder.dispose);
  return recorder;
});

MessagingRepository _repo(Ref ref) => ref.watch(messagingRepositoryProvider);

final getConversationsProvider = Provider((ref) => GetConversations(_repo(ref)));
final getConversationProvider = Provider((ref) => GetConversation(_repo(ref)));
final getMessagesProvider = Provider((ref) => GetMessages(_repo(ref)));
final sendMessageProvider = Provider((ref) => SendMessage(_repo(ref)));
final sendPostToMemberProvider = Provider((ref) => SendPostToMember(_repo(ref)));
final sendAttachmentProvider = Provider((ref) => SendAttachment(_repo(ref)));
final getAttachmentUrlProvider = Provider((ref) => GetAttachmentUrl(_repo(ref)));
final editMessageProvider = Provider((ref) => EditMessage(_repo(ref)));
final deleteMessageProvider = Provider((ref) => DeleteMessage(_repo(ref)));
final reactToMessageProvider = Provider((ref) => ReactToMessage(_repo(ref)));
final markConversationReadProvider = Provider((ref) => MarkConversationRead(_repo(ref)));
final deleteConversationProvider = Provider((ref) => DeleteConversation(_repo(ref)));
final startConversationProvider = Provider((ref) => StartConversation(_repo(ref)));
final openSupportProvider = Provider((ref) => OpenSupport(_repo(ref)));
