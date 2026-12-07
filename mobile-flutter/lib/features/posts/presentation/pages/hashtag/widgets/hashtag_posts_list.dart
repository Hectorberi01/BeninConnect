import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/presentation/pages/hashtag/logic/hashtag_view.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/interactive_post_card.dart';
import 'package:beninconnect/shared/widgets/post_grid.dart';
import 'package:beninconnect/shared/widgets/segmented_control.dart';
import 'package:flutter/material.dart';

/// Publications du hashtag en grille ou en fil, ou état vide.
class HashtagPostsList extends StatefulWidget {
  const HashtagPostsList({super.key, required this.tag, required this.posts, required this.authors});

  final String tag;
  final List<Post> posts;
  final Map<String, User> authors;

  @override
  State<HashtagPostsList> createState() => _HashtagPostsListState();
}

class _HashtagPostsListState extends State<HashtagPostsList> {
  var _view = HashtagView.grid;

  @override
  Widget build(BuildContext context) {
    final posts = widget.posts;
    if (posts.isEmpty) {
      return Center(
        child: EmptyStateView(
          icon: Icons.tag,
          title: 'Aucune publication',
          message: "Personne n'a encore utilisé #${widget.tag}.",
        ),
      );
    }
    final isGrid = _view == HashtagView.grid;
    return ListView.builder(
      padding: EdgeInsets.only(top: 8, bottom: MediaQuery.paddingOf(context).bottom + 32),
      itemCount: isGrid ? 2 : posts.length + 1,
      itemBuilder: (_, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SegmentedControl<HashtagView>(
              options: [for (final v in HashtagView.values) SelectOption(value: v, label: v.label)],
              value: _view,
              onChanged: (v) => setState(() => _view = v),
            ),
          );
        }
        if (isGrid) return PostGrid(posts: posts);
        final post = posts[i - 1];
        return InteractivePostCard(key: ValueKey(post.id), post: post, author: widget.authors[post.authorId]);
      },
    );
  }
}
