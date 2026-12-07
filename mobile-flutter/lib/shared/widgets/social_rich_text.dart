import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/external_links.dart';
import 'package:beninconnect/features/posts/domain/social_text/social_text_parser.dart';
import 'package:beninconnect/features/posts/domain/social_text/social_text_part.dart';
import 'package:beninconnect/features/users/presentation/controllers/users_cache_controller.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Texte avec @mentions, #hashtags et liens cliquables.
class SocialRichText extends ConsumerStatefulWidget {
  const SocialRichText({
    super.key,
    required this.text,
    this.mentionIds = const [],
    this.maxLines,
    this.style = AppTextStyles.body,
    this.color,
  });

  final String text;

  /// Couleur du texte et des liens (bulle de message sur fond vert).
  final Color? color;
  final List<String> mentionIds;
  final int? maxLines;
  final TextStyle style;

  @override
  ConsumerState<SocialRichText> createState() => _SocialRichTextState();
}

class _SocialRichTextState extends ConsumerState<SocialRichText> {
  final _recognizers = <TapGestureRecognizer>[];

  static final _postLink = RegExp('^${RegExp.escape(AppConfig.siteUrl)}/post/([0-9a-fA-F-]{36})', caseSensitive: false);

  @override
  void initState() {
    super.initState();
    _ensureMentions();
  }

  @override
  void didUpdateWidget(covariant SocialRichText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mentionIds != widget.mentionIds) _ensureMentions();
  }

  void _ensureMentions() {
    if (widget.mentionIds.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => mounted ? ref.read(usersCacheControllerProvider.notifier).ensure(widget.mentionIds) : null,
    );
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  TapGestureRecognizer _onTap(VoidCallback action) {
    final recognizer = TapGestureRecognizer()..onTap = action;
    _recognizers.add(recognizer);
    return recognizer;
  }

  void _openLink(String url) {
    final postId = _postLink.firstMatch(url)?.group(1);
    if (postId != null) {
      context.push(AppRoutes.post(postId));
    } else {
      ExternalLinks.open(url);
    }
  }

  /// « monbenin.com/post/… » : sans schéma ni www, raccourci à 40 caractères.
  static String _shortUrl(String url) {
    final bare = url.replaceFirst(RegExp(r'^https?://(www\.)?', caseSensitive: false), '');
    return bare.length > 40 ? '${bare.substring(0, 39)}…' : bare;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final users = ref.watch(usersCacheControllerProvider);
    final mentioned = [
      for (final id in widget.mentionIds)
        if (users[id] case final user?) (id: user.id, displayName: user.displayName),
    ];
    _disposeRecognizers();
    final linkStyle = TextStyle(
      color: widget.color ?? colors.primary,
      fontWeight: FontWeight.w600,
      decoration: widget.color == null ? null : TextDecoration.underline,
    );

    final spans = [
      for (final part in SocialTextParser.parse(widget.text, mentioned: mentioned))
        switch (part) {
          PlainPart() => TextSpan(text: part.text),
          TagPart(:final tag) => TextSpan(
              text: part.text,
              style: linkStyle,
              recognizer: _onTap(() => context.push(AppRoutes.tag(tag))),
            ),
          MentionPart(:final userId) => TextSpan(
              text: part.text,
              style: linkStyle,
              recognizer: _onTap(() => context.push(AppRoutes.user(userId))),
            ),
          LinkPart(:final url) => TextSpan(
              text: _shortUrl(url),
              style: TextStyle(color: widget.color ?? colors.primary, decoration: TextDecoration.underline),
              recognizer: _onTap(() => _openLink(url)),
            ),
        },
    ];
    return Text.rich(
      TextSpan(style: widget.style.copyWith(color: widget.color ?? colors.text), children: spans),
      maxLines: widget.maxLines,
      overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}
