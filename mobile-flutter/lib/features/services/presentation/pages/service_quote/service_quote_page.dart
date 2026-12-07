import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/services/domain/entities/new_service_request.dart';
import 'package:beninconnect/features/services/domain/rules/quote_rules.dart';
import 'package:beninconnect/features/services/presentation/pages/service_quote/logic/quote_sender.dart';
import 'package:beninconnect/features/services/presentation/pages/service_quote/logic/service_quote_args.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/city_field.dart';
import 'package:beninconnect/shared/widgets/day_picker_field.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Demande de devis : le message part dans la messagerie, le prestataire accepte ou refuse.
class ServiceQuotePage extends ConsumerStatefulWidget {
  const ServiceQuotePage({super.key, required this.args});

  final ServiceQuoteArgs args;

  @override
  ConsumerState<ServiceQuotePage> createState() => _ServiceQuotePageState();
}

class _ServiceQuotePageState extends ConsumerState<ServiceQuotePage> {
  final _message = TextEditingController();
  late final _city = TextEditingController(text: ref.read(currentUserProvider)?.city ?? '');
  DateTime? _date;
  var _sending = false;

  @override
  void dispose() {
    _message.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final city = _city.text.trim();
    final result = await QuoteSender.send(
      ref,
      NewServiceRequest(
        offeringId: widget.args.offeringId,
        message: _message.text.trim(),
        preferredDate: _date,
        city: city.isEmpty ? null : city,
      ),
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (result.error case final error?) {
      AppToast.show(error, kind: ToastKind.error);
      return;
    }
    AppToast.show('Demande envoyée : retrouvez l’échange dans vos messages.', kind: ToastKind.success);
    final conversationId = result.request?.conversationId;
    if (conversationId != null) {
      context.pushReplacement(AppRoutes.conversation(conversationId));
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Demander un devis'),
            Expanded(
              child: ListenableBuilder(
                listenable: _message,
                builder: (context, _) => ListView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.paddingOf(context).bottom + 24),
                  children: [
                    Text(widget.args.title, style: AppTextStyles.h3.copyWith(color: colors.text)),
                    MutedText(widget.args.provider),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _message,
                      label: 'Votre demande',
                      placeholder: 'Décrivez votre besoin : prestation, lieu, contraintes…',
                      hint: '${QuoteRules.minMessage} caractères au moins.',
                      minLines: 4,
                      maxLines: 10,
                      maxLength: QuoteRules.maxMessage,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    DayPickerField(
                      label: 'Date souhaitée (facultatif)',
                      value: _date,
                      firstDate: DateUtils.dateOnly(DateTime.now()),
                      lastDate: DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 365)),
                      onChanged: (date) => setState(() => _date = date),
                    ),
                    CityField(controller: _city, label: 'Lieu de la prestation (facultatif)', placeholder: 'Ville'),
                    const NoticeBox(
                      icon: Icons.lock_outline,
                      text: 'Aucun paiement ne passe par BéninConnect : vous fixez le prix et le règlement directement '
                          'avec le prestataire. Ne payez jamais d’avance par transfert d’argent.',
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Envoyer la demande',
                      icon: Icons.send,
                      loading: _sending,
                      onPressed: QuoteRules.messageValid(_message.text) && QuoteRules.dateValid(_date) ? _send : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
