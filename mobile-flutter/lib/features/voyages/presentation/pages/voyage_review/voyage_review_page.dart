import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/voyages/di/voyages_providers.dart';
import 'package:beninconnect/features/voyages/domain/rules/booking_rules.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_action.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_providers.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/star_picker.dart';
import 'package:beninconnect/shared/widgets/voyages_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Avis après une livraison confirmée par le code (un par côté).
class VoyageReviewPage extends ConsumerStatefulWidget {
  const VoyageReviewPage({super.key, required this.bookingId, this.name});

  final String bookingId;
  final String? name;

  @override
  ConsumerState<VoyageReviewPage> createState() => _VoyageReviewPageState();
}

class _VoyageReviewPageState extends ConsumerState<VoyageReviewPage> {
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
    final done = await runVoyageAction(
      ref,
      () async {
        await ref.read(reviewBookingProvider)(widget.bookingId, rating: _rating, comment: comment.isEmpty ? null : comment);
        ref.invalidate(voyageReviewsProvider);
      },
      success: 'Merci pour votre avis.',
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (done) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return VoyagesGate(
      child: Scaffold(
        body: ScreenBackground(
          child: Column(
            children: [
              const ScreenHeader(title: 'Laisser un avis'),
              Expanded(
                child: ListView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.paddingOf(context).bottom + 24),
                  children: [
                    if (widget.name case final name?)
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.h3.copyWith(color: context.colors.text),
                      ),
                    const SizedBox(height: 12),
                    StarPicker(value: _rating, onChanged: (value) => setState(() => _rating = value)),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: MutedText(VoyageTexts.ratingLabels[_rating], textAlign: TextAlign.center),
                    ),
                    AppTextField(
                      controller: _comment,
                      label: 'Votre commentaire (facultatif)',
                      placeholder: 'Ponctualité, soin du colis, communication…',
                      minLines: 3,
                      maxLines: 6,
                      maxLength: BookingRules.maxDescription,
                      textCapitalization: TextCapitalization.sentences,
                    ),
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
      ),
    );
  }
}
