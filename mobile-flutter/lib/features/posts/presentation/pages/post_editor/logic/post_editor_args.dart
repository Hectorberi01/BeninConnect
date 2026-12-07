/// Nouvelle publication (éventuellement dans une communauté) ou modification.
class PostEditorArgs {
  const PostEditorArgs({this.editPostId, this.communityId});

  final String? editPostId;
  final String? communityId;

  bool get isEditing => editPostId != null;

  @override
  bool operator ==(Object other) =>
      other is PostEditorArgs && other.editPostId == editPostId && other.communityId == communityId;

  @override
  int get hashCode => Object.hash(editPostId, communityId);
}
