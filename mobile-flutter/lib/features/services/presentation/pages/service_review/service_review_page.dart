import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/outcome_toast.dart';
import 'package:beninconnect/features/services/domain/rules/quote_rules.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/features/services/presentation/pages/service_review/logic/review_sender.dart';
import 'package:beninconnect/shared/widgets/star_picker.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Avis vérifié, après une prestation terminée.
class ServiceReviewPage extends ConsumerStatefulWidget {
  const ServiceReviewPage({super.key, required this.requestId, this.provider});

  final String requestId;
  final String? provider;

  @override
  ConsumerState<ServiceReviewPage> createState() => _ServiceReviewPageState();
}

class _ServiceReviewPageState extends ConsumerState<ServiceReviewPage> {
  final _comment = TextEditingController();
  var _rating = 0;
  var _sending = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final comment = _comment.text.trim();
    final outcome = await ReviewSender.send(
      ref,
      widget.requestId,
      rating: _rating,
      comment: comment.isEmpty ? null : comment,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (showOutcome(outcome)) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final info = ref.watch(servicesInfoProvider).value;
    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Laisser un avis'),
            Expanded(
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.paddingOf(context).bottom + 24),
                children: [
                  if (widget.provider case final provider?)
                    Text(provider, style: AppTextStyles.h3.copyWith(color: context.colors.text)),
                  const SizedBox(height: 12),
                  StarPicker(value: _rating, onChanged: (value) => setState(() => _rating = value)),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: MutedText(ServiceTexts.ratingLabels[_rating], textAlign: TextAlign.center),
                  ),
                  AppTextField(
                    controller: _comment,
                    label: 'Votre commentaire (facultatif)',
                    placeholder: 'Ponctualité, qualité, accueil…',
                    minLines: 3,
                    maxLines: 8,
                    maxLength: QuoteRules.maxMessage,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  if (info != null) NoticeBox(icon: Icons.verified_outlined, text: info.reviews),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Publier l’avis',
                    icon: Icons.star,
                    loading: _sending,
                    onPressed: _rating == 0 ? null : _send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
