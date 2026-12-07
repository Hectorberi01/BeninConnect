import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/entities/event_filter.dart';
import 'package:beninconnect/features/events/domain/repositories/events_repository.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/repositories/posts_repository.dart';
import 'package:beninconnect/features/search/domain/entities/search_results.dart';
import 'package:beninconnect/features/search/domain/entities/search_scope.dart';
import 'package:beninconnect/features/search/domain/rules/search_rules.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/features/users/domain/repositories/users_repository.dart';

/// Membres, publications (ou hashtag) et événements, en parallèle, selon la portée.
class SearchEverything {
  const SearchEverything(this._users, this._posts, this._events);

  final UsersRepository _users;
  final PostsRepository _posts;
  final EventsRepository _events;

  Future<SearchResults> call(String query, SearchScope scope) async {
    final q = query.trim();
    final tag = SearchRules.hashtag(q);
    final (people, posts, events) = await (
      scope.includes(SearchScope.people) ? _users.searchUsers(q) : Future.value(const <User>[]),
      scope.includes(SearchScope.posts)
          ? (tag != null ? _posts.getTagPosts(tag.toLowerCase()) : _posts.searchPosts(q))
          : Future.value(const <Post>[]),
      scope.includes(SearchScope.events)
          ? _events.getEvents(EventFilter(search: q))
          : Future.value(const <CommunityEvent>[]),
    ).wait;
    final authorIds = {for (final p in posts) p.authorId};
    final authors = authorIds.isEmpty ? const <User>[] : await _users.getUsersByIds(authorIds);
    return SearchResults(
      people: people,
      posts: posts,
      authors: {for (final u in authors) u.id: u},
      events: events,
    );
  }
}
