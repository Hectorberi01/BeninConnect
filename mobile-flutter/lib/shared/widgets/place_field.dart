import 'package:beninconnect/core/utils/capitalize_first_formatter.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/place_suggestion_list.dart';
import 'package:flutter/material.dart';

/// Champ de lieu avec suggestions affichées tant qu'il a le focus.
class PlaceField extends StatefulWidget {
  const PlaceField({
    super.key,
    required this.controller,
    required this.label,
    required this.suggestionsFor,
    this.placeholder,
    this.error,
    this.hint,
    this.autofillHint,
  });

  final TextEditingController controller;
  final String label;
  final List<PlaceSuggestion> Function(String text) suggestionsFor;
  final String? placeholder;
  final String? error;
  final String? hint;
  final String? autofillHint;

  @override
  State<PlaceField> createState() => _PlaceFieldState();
}

class _PlaceFieldState extends State<PlaceField> {
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      skipTraversal: true,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final items = _focused ? widget.suggestionsFor(widget.controller.text) : const <PlaceSuggestion>[];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: widget.controller,
                label: widget.label,
                placeholder: widget.placeholder,
                error: widget.error,
                hint: widget.hint,
                autocorrect: false,
                textCapitalization: TextCapitalization.words,
                inputFormatters: const [CapitalizeFirstFormatter()],
                autofillHints: widget.autofillHint == null ? null : [widget.autofillHint!],
              ),
              // Appui sur une suggestion : compté dans le champ, qui garde le focus.
              if (items.isNotEmpty) TextFieldTapRegion(child: PlaceSuggestionList(items: items)),
            ],
          );
        },
      ),
    );
  }
}
