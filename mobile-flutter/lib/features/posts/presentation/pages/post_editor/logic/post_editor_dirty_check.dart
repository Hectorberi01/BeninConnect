import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/editor_media.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/post_editor_state.dart';

/// Le brouillon a-t-il changé ? (confirmation avant de quitter, bouton Enregistrer).
abstract final class PostEditorDirtyCheck {
  static bool isDirty(PostEditorState state, String content) {
    final original = state.original;
    if (original == null) {
      return content.trim().isNotEmpty || state.photos.isNotEmpty || state.video != null;
    }
    final photos = state.photos.map((p) => p.displayPath).join('|');
    final videoPath = switch (state.video) {
      RemoteVideo(:final path) => path,
      DeviceVideo(:final video) => video.path,
      null => null,
    };
    return content.trim() != original.content ||
        photos != original.photos.join('|') ||
        videoPath != original.videoPath ||
        state.visibility != original.visibility;
  }
}
