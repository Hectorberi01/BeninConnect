import 'package:beninconnect/core/ui/layout_metrics.dart';
import 'package:flutter/material.dart';

/// Défilement des formulaires : clavier, largeur maximale, en-tête fixe facultatif.
class FormScrollView extends StatelessWidget {
  const FormScrollView({super.key, required this.children, this.header});

  final List<Widget> children;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ?header,
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              20,
              header == null ? MediaQuery.paddingOf(context).top + 20 : 20,
              20,
              MediaQuery.paddingOf(context).bottom + 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: LayoutMetrics.formMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
