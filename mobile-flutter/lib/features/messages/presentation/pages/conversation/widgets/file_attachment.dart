import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/utils/external_links.dart';
import 'package:beninconnect/core/utils/file_size_formatter.dart';
import 'package:beninconnect/features/messages/domain/entities/message_attachment.dart';
import 'package:beninconnect/features/messages/presentation/controllers/attachment_url_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Document PDF ; un appui l'ouvre (lien demandé à ce moment-là).
class FileAttachment extends ConsumerWidget {
  const FileAttachment({super.key, required this.messageId, required this.attachment, required this.mine});

  final String messageId;
  final MessageAttachment attachment;
  final bool mine;

  Future<void> _open(WidgetRef ref) async {
    try {
      ref.invalidate(attachmentUrlProvider(messageId));
      await ExternalLinks.open(await ref.read(attachmentUrlProvider(messageId).future));
    } catch (_) {
      AppToast.show("Impossible d'ouvrir le document.", kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: 'Ouvrir ${attachment.fileName}',
      child: GestureDetector(
        onTap: () => _open(ref),
        child: Container(
          width: 240,
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: mine ? Colors.white.withValues(alpha: 0.16) : colors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          child: Row(
            children: [
              Icon(Icons.picture_as_pdf, size: 34, color: mine ? Colors.white : colors.error),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attachment.fileName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label.copyWith(fontSize: 15, color: mine ? Colors.white : colors.text),
                    ),
                    if (attachment.size > 0)
                      Text(
                        'PDF · ${FileSizeFormatter.format(attachment.size)}',
                        style: AppTextStyles.caption.copyWith(
                          color: mine ? const Color(0xFFD1FAE5) : colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
