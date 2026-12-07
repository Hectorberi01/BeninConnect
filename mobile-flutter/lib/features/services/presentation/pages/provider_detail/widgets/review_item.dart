import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/services/domain/entities/service_review.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_detail/widgets/review_reply_form.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/star_rating.dart';
import 'package:flutter/material.dart';

/// Avis : note, auteur, date, commentaire, réponse du prestataire, signalement.
class ReviewItem extends StatefulWidget {
  const ReviewItem({super.key, required this.review, required this.canReply, required this.onReply, required this.onReport});

  final ServiceReview review;
  final bool canReply;
  final Future<bool> Function(String text) onReply;
  final VoidCallback onReport;

  @override
  State<ReviewItem> createState() => _ReviewItemState();
}

class _ReviewItemState extends State<ReviewItem> {
  var _replying = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final r = widget.review;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.border, width: 0.5))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StarRating(value: r.rating.toDouble()),
              const SizedBox(width: 8),
              Expanded(child: Text(r.authorName, style: AppTextStyles.label.copyWith(color: colors.text))),
              const AppTag(label: 'Avis vérifié', tone: AppTagTone.neutral),
            ],
          ),
          const SizedBox(height: 2),
          MutedText('${DateFormatter.longDate(r.createdAt)}${r.updatedAt == null ? '' : ' · modifié'}'),
          if (r.comment case final comment?) ...[
            const SizedBox(height: 6),
            Text(comment, style: AppTextStyles.body.copyWith(color: colors.text)),
          ],
          if (r.providerReply case final reply?)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(border: Border(left: BorderSide(color: colors.primary, width: 2))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const MutedText('Réponse du prestataire'),
                  Text(reply, style: AppTextStyles.body.copyWith(color: colors.text)),
                ],
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (widget.canReply && !_replying)
                AppButton(
                  label: 'Répondre',
                  kind: AppButtonKind.secondary,
                  small: true,
                  onPressed: () => setState(() => _replying = true),
                ),
              IconButton(
                tooltip: 'Signaler cet avis',
                iconSize: 18,
                icon: const Icon(Icons.flag_outlined),
                onPressed: widget.onReport,
              ),
            ],
          ),
          if (widget.canReply && _replying)
            ReviewReplyForm(
              onSubmit: (text) async {
                final done = await widget.onReply(text);
                if (done && mounted) setState(() => _replying = false);
                return done;
              },
            ),
        ],
      ),
    );
  }
}
