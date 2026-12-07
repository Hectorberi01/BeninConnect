import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/post_visibility_labels.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/select_field.dart';
import 'package:flutter/material.dart';

/// Communauté (création seulement) et visibilité.
class EditorOptionsSection extends StatelessWidget {
  const EditorOptionsSection({
    super.key,
    required this.isEditing,
    required this.communityId,
    required this.communities,
    required this.visibility,
    required this.onCommunityChanged,
    required this.onVisibilityChanged,
  });

  final bool isEditing;
  final String? communityId;
  final List<Community> communities;
  final PostVisibility visibility;
  final ValueChanged<String?> onCommunityChanged;
  final ValueChanged<PostVisibility> onVisibilityChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // La communauté d'une publication ne change pas après coup.
        if (!isEditing)
          SelectField<String?>(
            label: 'Communauté',
            value: communityId,
            onChanged: onCommunityChanged,
            options: [
              const SelectOption(value: null, label: 'Aucune (fil public)'),
              for (final c in communities) SelectOption(value: c.id, label: c.name),
            ],
          ),
        SelectField<PostVisibility>(
          label: 'Visibilité',
          value: visibility,
          onChanged: onVisibilityChanged,
          options: [
            for (final v in PostVisibility.values)
              if (v != PostVisibility.communityMembers || communityId != null)
                SelectOption(value: v, label: v.label, description: v.description),
          ],
        ),
      ],
    );
  }
}
