import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';
import 'package:flutter_test/flutter_test.dart';

Post _post({List<String> likedBy = const [], List<String> images = const [], String? image, String? video}) => Post(
      id: 'p1',
      authorId: 'a1',
      communityId: null,
      content: 'Bonjour',
      imagePath: image,
      createdAt: DateTime(2026),
      visibility: PostVisibility.public,
      likedBy: likedBy,
      commentCount: 0,
      shareCount: 0,
      images: images,
      videoPath: video,
    );

void main() {
  test("ajoute puis retire le j'aime", () {
    final liked = _post().toggleLikeBy('u1');
    expect(liked.isLikedBy('u1'), isTrue);
    expect(liked.toggleLikeBy('u1').likeCount, 0);
  });

  test('photos : carrousel prioritaire, sinon image seule', () {
    expect(_post(images: ['a.jpg', 'b.jpg'], image: 'a.jpg').photos, ['a.jpg', 'b.jpg']);
    expect(_post(image: 'a.jpg').photos, ['a.jpg']);
  });

  test("la miniature d'une vidéo n'est pas une photo", () {
    expect(_post(image: 'thumb.jpg', video: 'uploads/v.mp4').photos, isEmpty);
  });
}
