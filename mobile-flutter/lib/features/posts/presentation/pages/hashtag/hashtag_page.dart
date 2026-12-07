import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/posts/domain/social_text/social_text_parser.dart';
import 'package:beninconnect/features/posts/presentation/pages/hashtag/logic/hashtag_controller.dart';
import 'package:beninconnect/features/posts/presentation/pages/hashtag/widgets/hashtag_posts_list.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Publications d'un hashtag (#cotonou).
class HashtagPage extends ConsumerWidget {
  const HashtagPage({super.key, required this.rawTag});

  final String rawTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tag = SocialTextParser.normalizeTag(rawTag);
    final provider = hashtagControllerProvider(tag);
    final state = ref.watch(provider);
    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            ScreenHeader(
              title: '#$tag',
              subtitle: state.status == LoadStatus.ready ? DateFormatter.plural(state.posts.length, 'publication') : null,
            ),
            Expanded(
              child: switch (state.status) {
                LoadStatus.loading => const LoadingView(),
                LoadStatus.failure => Center(
                    child: ErrorStateView(message: state.errorMessage ?? '', onRetry: ref.read(provider.notifier).load),
                  ),
                LoadStatus.ready => HashtagPostsList(tag: tag, posts: state.posts, authors: state.authors),
              },
            ),
          ],
        ),
      ),
    );
  }
}
