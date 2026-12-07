import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/features/media/presentation/pages/photo_viewer/logic/photo_viewer_args.dart';
import 'package:beninconnect/features/messages/presentation/controllers/attachment_url_provider.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Photo d'un message ; un appui l'agrandit.
class PhotoAttachment extends ConsumerWidget {
  const PhotoAttachment({super.key, required this.messageId, required this.mine});

  final String messageId;
  final bool mine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(attachmentUrlProvider(messageId)).value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: SizedBox.square(
          dimension: 230,
          child: url == null
              ? Center(child: CircularProgressIndicator(color: mine ? Colors.white : null))
              : Semantics(
                  button: true,
                  label: 'Photo, toucher pour agrandir',
                  child: GestureDetector(
                    onTap: () => context.push(AppRoutes.photos, extra: PhotoViewerArgs(paths: [url])),
                    child: AppImage(path: url),
                  ),
                ),
        ),
      ),
    );
  }
}
