import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Résultats venant de l'API (les communautés sont filtrées sur la liste déjà chargée).
class SearchResults {
  const SearchResults({
    this.people = const [],
    this.posts = const [],
    this.authors = const {},
    this.events = const [],
  });

  final List<User> people;
  final List<Post> posts;

  /// Auteurs des publications, par id.
  final Map<String, User> authors;
  final List<CommunityEvent> events;

  SearchResults withPosts(List<Post> value) => SearchResults(people: people, posts: value, authors: authors, events: events);
}
