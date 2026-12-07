import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/editor_media.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/post_editor_dirty_check.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/post_editor_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../post_fixture.dart';

void main() {
  group('PostEditorDirtyCheck en création', () {
    test('brouillon vide : rien à abandonner', () {
      expect(PostEditorDirtyCheck.isDirty(const PostEditorState(), '  '), isFalse);
    });

    test('texte ou photo : brouillon modifié', () {
      expect(PostEditorDirtyCheck.isDirty(const PostEditorState(), 'Salut'), isTrue);
      const photo = DevicePhoto(LocalPhoto(path: '/tmp/a.jpg', mimeType: 'image/jpeg', fileName: 'a.jpg'));
      expect(PostEditorDirtyCheck.isDirty(const PostEditorState(photos: [photo]), ''), isTrue);
    });
  });

  group('PostEditorDirtyCheck en modification', () {
    final original = postFixture(content: 'Bonjour');
    final state = PostEditorState(original: original);

    test('rien de changé', () {
      expect(PostEditorDirtyCheck.isDirty(state, ' Bonjour '), isFalse);
    });

    test('texte, photos ou visibilité changés', () {
      expect(PostEditorDirtyCheck.isDirty(state, 'Bonsoir'), isTrue);
      expect(
        PostEditorDirtyCheck.isDirty(PostEditorState(original: original, photos: const [RemotePhoto('uploads/x.jpg')]), 'Bonjour'),
        isTrue,
      );
      expect(
        PostEditorDirtyCheck.isDirty(
          PostEditorState(original: original, visibility: PostVisibility.communityMembers),
          'Bonjour',
        ),
        isTrue,
      );
    });
  });
}
