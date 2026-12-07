import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/media/presentation/controllers/capture_source_picker.dart';
import 'package:beninconnect/features/posts/domain/social_text/mention_editing.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/post_editor_args.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/post_editor_controller.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/post_editor_dirty_check.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/post_editor_state.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/logic/post_visibility_labels.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/widgets/editor_author_header.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/widgets/editor_media_buttons.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/widgets/editor_options_section.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/widgets/editor_photo_strip.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/widgets/editor_video_preview.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_editor/widgets/post_content_field.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/form_error_banner.dart';
import 'package:beninconnect/shared/widgets/form_scroll_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/mention_suggestions.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Nouvelle publication, ou modification d'une publication existante.
class PostEditorPage extends ConsumerStatefulWidget {
  const PostEditorPage({super.key, required this.args});

  final PostEditorArgs args;

  @override
  ConsumerState<PostEditorPage> createState() => _PostEditorPageState();
}

class _PostEditorPageState extends ConsumerState<PostEditorPage> {
  final _content = TextEditingController();
  bool _contentLoaded = false;

  /// Vrai une fois la sortie confirmée (ou la publication en ligne).
  bool _leaving = false;

  PostEditorController get _controller => ref.read(postEditorControllerProvider(widget.args).notifier);

  @override
  void initState() {
    super.initState();
    // Compteur, suggestions de mention et bouton suivent la saisie.
    _content.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  int get _cursor => _content.selection.isValid ? _content.selection.end : _content.text.length;

  void _pickMention(User user) {
    final member = (id: user.id, displayName: user.displayName);
    final next = MentionEditing.insert(_content.text, _cursor, member);
    _content.value = TextEditingValue(text: next.text, selection: TextSelection.collapsed(offset: next.cursor));
    _controller.addMention(member);
  }

  Future<void> _addPhotos() async {
    final source = await CaptureSourcePicker.show(context, title: 'Ajouter une photo');
    if (source != null) await _controller.addPhotos(source);
  }

  Future<void> _chooseVideo() async {
    final source = await CaptureSourcePicker.show(context, title: 'Ajouter une vidéo', video: true);
    if (source != null) await _controller.chooseVideo(source);
  }

  Future<void> _publish() async {
    final post = await _controller.publish(_content.text);
    if (post == null || !mounted) return;
    AppToast.show(
      widget.args.isEditing ? 'Publication modifiée.' : 'Votre publication est en ligne.',
      kind: ToastKind.success,
    );
    _leaveAfterFrame();
  }

  // PopScope relu après reconstruction : la sortie n'est plus bloquée.
  void _leaveAfterFrame() {
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  Future<void> _confirmLeave() async {
    final editing = widget.args.isEditing;
    final confirmed = await ConfirmDialog.show(
      context,
      title: editing ? 'Abandonner les modifications ?' : 'Abandonner la publication ?',
      message: editing ? 'Vos changements ne seront pas enregistrés.' : 'Votre texte ne sera pas conservé.',
      confirmLabel: 'Abandonner',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    _leaveAfterFrame();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    if (me == null) return const SizedBox.shrink();
    final state = ref.watch(postEditorControllerProvider(widget.args));

    // Modification : texte d'origine placé une fois chargé.
    final original = state.original;
    if (!_contentLoaded && original != null) {
      _contentLoaded = true;
      _content.text = original.content;
    }
    final dirty = PostEditorDirtyCheck.isDirty(state, _content.text);
    final editing = widget.args.isEditing;
    final canPublish = _content.text.trim().isNotEmpty && (!editing || dirty) && state.status == LoadStatus.ready;

    return PopScope(
      canPop: !dirty || _leaving || state.isPublishing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        body: ScreenBackground(
          child: switch (state.status) {
            LoadStatus.loading => Column(
                children: [
                  ScreenHeader(title: editing ? 'Modifier la publication' : 'Nouvelle publication'),
                  const Expanded(child: LoadingView()),
                ],
              ),
            LoadStatus.failure => Column(
                children: [
                  const ScreenHeader(title: 'Publication'),
                  Expanded(child: Center(child: ErrorStateView(message: state.error ?? '', onRetry: _controller.load))),
                ],
              ),
            LoadStatus.ready => FormScrollView(
                header: ScreenHeader(
                  title: editing ? 'Modifier la publication' : 'Nouvelle publication',
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: AppButton(
                        label: editing ? 'Enregistrer' : 'Publier',
                        small: true,
                        loading: state.isPublishing,
                        onPressed: canPublish && !state.isPreparingVideo ? _publish : null,
                      ),
                    ),
                  ],
                ),
                children: _form(state, me),
              ),
          },
        ),
      ),
    );
  }

  List<Widget> _form(PostEditorState state, User me) {
    final mention = MentionEditing.queryAt(_content.text, _cursor);
    final video = state.video;
    return [
      EditorAuthorHeader(me: me, visibilityLabel: state.visibility.label),
      FormErrorBanner(message: state.error),
      PostContentField(controller: _content, firstName: me.firstName),
      if (mention != null && mention.query.isNotEmpty)
        MentionSuggestions(query: mention.query, onPicked: _pickMention),
      if (state.photos.isNotEmpty) EditorPhotoStrip(photos: state.photos, onRemove: _controller.removePhoto),
      if (video != null) EditorVideoPreview(video: video, onRemove: _controller.removeVideo),
      if (state.uploadLabel != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: MutedText(state.uploadLabel!, color: Theme.of(context).colorScheme.primary),
        ),
      EditorMediaButtons(
        hasPhotos: state.photos.isNotEmpty,
        hasVideo: video != null,
        canAddPhotos: _controller.remainingPhotos > 0,
        isPreparingVideo: state.isPreparingVideo,
        onAddPhotos: _addPhotos,
        onChooseVideo: _chooseVideo,
      ),
      const SizedBox(height: 16),
      EditorOptionsSection(
        isEditing: widget.args.isEditing,
        communityId: state.communityId,
        communities: state.communities,
        visibility: state.visibility,
        onCommunityChanged: _controller.setCommunity,
        onVisibilityChanged: _controller.setVisibility,
      ),
    ];
  }
}
