import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/voyages/domain/entities/route_alert_input.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_place_rules.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/day_picker_field.dart';
import 'package:beninconnect/shared/widgets/place_fields.dart';
import 'package:flutter/material.dart';

/// Nouvelle alerte : départ et arrivée (pays obligatoires), date limite facultative.
class NewAlertForm extends StatefulWidget {
  const NewAlertForm({super.key, required this.onCreate});

  /// Vrai si l'alerte est créée (le formulaire se vide).
  final Future<bool> Function(RouteAlertInput input) onCreate;

  @override
  State<NewAlertForm> createState() => _NewAlertFormState();
}

class _NewAlertFormState extends State<NewAlertForm> {
  final _fromCity = TextEditingController();
  final _fromCountry = TextEditingController();
  final _toCity = TextEditingController();
  final _toCountry = TextEditingController();
  DateTime? _before;
  var _sending = false;

  List<TextEditingController> get _all => [_fromCity, _fromCountry, _toCity, _toCountry];

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _create(RouteAlertInput input) async {
    setState(() => _sending = true);
    final created = await widget.onCreate(input);
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (created) {
        for (final c in _all) {
          c.clear();
        }
        _before = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final today = TripDay.today();
    return ListenableBuilder(
      listenable: Listenable.merge(_all),
      builder: (context, _) {
        final from = TripPlaceRules.of(_fromCity.text, _fromCountry.text);
        final to = TripPlaceRules.of(_toCity.text, _toCountry.text);
        final ready = (from?.country.isNotEmpty ?? false) && (to?.country.isNotEmpty ?? false);
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Nouvelle alerte', style: AppTextStyles.h3.copyWith(color: context.colors.text)),
              const SizedBox(height: 8),
              PlaceFields(label: 'Départ', city: _fromCity, country: _fromCountry),
              PlaceFields(label: 'Arrivée', city: _toCity, country: _toCountry),
              DayPickerField(
                label: 'Départ avant le (facultatif)',
                value: _before,
                firstDate: today,
                lastDate: today.add(const Duration(days: 365)),
                onChanged: (day) => setState(() => _before = day),
              ),
              AppButton(
                label: 'Créer l’alerte',
                icon: Icons.notification_add_outlined,
                loading: _sending,
                onPressed: ready ? () => _create(RouteAlertInput(from: from!, to: to!, before: _before)) : null,
              ),
            ],
          ),
        );
      },
    );
  }
}
