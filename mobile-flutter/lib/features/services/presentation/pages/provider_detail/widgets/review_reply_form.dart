import 'package:beninconnect/features/services/domain/rules/quote_rules.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:flutter/material.dart';

/// Réponse du prestataire à un avis (une seule fois).
class ReviewReplyForm extends StatefulWidget {
  const ReviewReplyForm({super.key, required this.onSubmit});

  /// Vrai si la réponse est publiée.
  final Future<bool> Function(String text) onSubmit;

  @override
  State<ReviewReplyForm> createState() => _ReviewReplyFormState();
}

class _ReviewReplyFormState extends State<ReviewReplyForm> {
  final _text = TextEditingController();
  var _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _sending = true);
    await widget.onSubmit(_text.text.trim());
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        AppTextField(
          controller: _text,
          label: 'Votre réponse (une seule fois)',
          minLines: 2,
          maxLines: 5,
          maxLength: QuoteRules.maxReply,
          onChanged: (_) => setState(() {}),
        ),
        AppButton(
          label: 'Publier la réponse',
          small: true,
          loading: _sending,
          onPressed: _text.text.trim().length < 2 ? null : _submit,
        ),
      ],
    );
  }
}
