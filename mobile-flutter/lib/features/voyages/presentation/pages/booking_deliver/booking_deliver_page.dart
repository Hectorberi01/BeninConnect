import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/voyages/di/voyages_providers.dart';
import 'package:beninconnect/features/voyages/domain/rules/delivery_code_rules.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyages_refresh.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/voyages_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Le voyageur saisit le code donné par le destinataire (5 essais au plus).
class BookingDeliverPage extends ConsumerStatefulWidget {
  const BookingDeliverPage({super.key, required this.bookingId, this.senderName});

  final String bookingId;
  final String? senderName;

  @override
  ConsumerState<BookingDeliverPage> createState() => _BookingDeliverPageState();
}

class _BookingDeliverPageState extends ConsumerState<BookingDeliverPage> {
  final _code = TextEditingController();
  String? _error;
  var _sending = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(deliverBookingProvider)(widget.bookingId, _code.text);
      VoyagesRefresh.all(ref);
      AppToast.show('Livraison confirmée.', kind: ToastKind.success);
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = AppException.messageOf(error));
      _code.clear();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return VoyagesGate(
      child: Scaffold(
        body: ScreenBackground(
          child: Column(
            children: [
              const ScreenHeader(title: 'Confirmer la livraison'),
              Expanded(
                child: ListenableBuilder(
                  listenable: _code,
                  builder: (context, _) => ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text('Code de remise', style: AppTextStyles.h3.copyWith(color: context.colors.text)),
                      const SizedBox(height: 4),
                      MutedText(
                        'Demandez au destinataire le code à 6 chiffres reçu de ${widget.senderName ?? 'l’expéditeur'}.',
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        controller: _code,
                        label: 'Code',
                        placeholder: '000000',
                        error: _error,
                        keyboardType: TextInputType.number,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        maxLength: DeliveryCodeRules.length,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                      const NoticeBox(
                        icon: Icons.key_outlined,
                        text: '5 essais au plus. Au-delà, l’expéditeur doit générer un nouveau code.',
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Confirmer la livraison',
                        icon: Icons.check,
                        loading: _sending,
                        onPressed: DeliveryCodeRules.valid(_code.text) ? _submit : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
