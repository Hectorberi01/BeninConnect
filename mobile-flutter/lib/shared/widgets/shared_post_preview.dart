import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_preview_provider.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Aperçu compact d'une publication ; un appui l'ouvre.
class SharedPostPreview extends ConsumerWidget {
  const SharedPostPreview({super.key, required this.postId, this.onDark = false});

  final String postId;

  /// Posé sur une bulle verte (mes messages).
  final bool onDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final preview = ref.watch(postPreviewProvider(postId));
    final textColor = onDark ? Colors.white : colors.text;
    final border = onDark ? Colors.white.withValues(alpha: 0.35) : colors.border;
    final data = preview.value;
    final cover = data == null ? null : data.post.photos.firstOrNull ?? data.post.imagePath;

    return Semantics(
      button: true,
      label: 'Ouvrir la publication',
      child: GestureDetector(
        onTap: () => context.push(AppRoutes.post(postId)),
        child: Container(
          width: 230,
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(border: Border.all(color: border), borderRadius: BorderRadius.circular(14)),
          clipBehavior: Clip.antiAlias,
          child: preview.hasError
              ? Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    'Publication indisponible',
                    style: AppTextStyles.caption.copyWith(color: textColor, fontStyle: FontStyle.italic),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (cover != null) SizedBox(height: 120, width: double.infinity, child: AppImage(path: cover)),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (data?.author case final author?) ...[
                                AppAvatar(
                                  initials: author.initials,
                                  color: ColorParser.fromHex(author.avatarColor),
                                  imagePath: author.avatarImage,
                                  size: 22,
                                ),
                                const SizedBox(width: 6),
                              ],
                              Expanded(
                                child: Text(
                                  data?.author?.displayName ?? 'Publication',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.label.copyWith(color: textColor),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            data?.post.content ?? 'Chargement…',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(fontSize: 14, color: textColor),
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
