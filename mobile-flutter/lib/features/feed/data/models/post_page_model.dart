import 'package:beninconnect/core/pagination/paged.dart';
import 'package:beninconnect/features/posts/data/models/post_model.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';

/// Conversion JSON → page de publications ({ items, totalCount, skip }).
abstract final class PostPageModel {
  static Paged<Post> fromJson(Map<String, Object?> json) => Paged(
        items: (json['items'] as List<Object?>? ?? const [])
            .cast<Map<String, Object?>>()
            .map(PostModel.fromJson)
            .toList(),
        totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
        skip: (json['skip'] as num?)?.toInt() ?? 0,
      );
}
