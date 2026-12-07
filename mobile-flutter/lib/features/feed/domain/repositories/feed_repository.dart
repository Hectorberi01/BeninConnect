import 'package:beninconnect/core/pagination/paged.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';

abstract interface class FeedRepository {
  Future<Paged<Post>> getFeed({required int skip, required int take});
}
