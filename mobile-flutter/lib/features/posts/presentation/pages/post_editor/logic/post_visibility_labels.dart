import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';

/// Libellés de la visibilité d'une publication.
extension PostVisibilityLabels on PostVisibility {
  String get label => switch (this) {
        PostVisibility.public => 'Public',
        PostVisibility.communityMembers => 'Membres de la communauté',
        PostVisibility.onlyMe => 'Moi uniquement',
      };

  String get description => switch (this) {
        PostVisibility.public => 'Visible par tous les membres de BéninConnect',
        PostVisibility.communityMembers => 'Visible uniquement dans la communauté choisie',
        PostVisibility.onlyMe => 'Brouillon visible seulement par vous',
      };
}
