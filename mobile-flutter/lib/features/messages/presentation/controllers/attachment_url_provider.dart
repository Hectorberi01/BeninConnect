import 'dart:async';

import 'package:beninconnect/features/messages/di/messages_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lien signé d'une pièce jointe (valable 10 min) : gardé 8 min puis redemandé.
final attachmentUrlProvider = FutureProvider.autoDispose.family<String, String>((ref, messageId) async {
  final url = await ref.watch(getAttachmentUrlProvider)(messageId);
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 8), link.close);
  ref.onDispose(timer.cancel);
  return url;
});
