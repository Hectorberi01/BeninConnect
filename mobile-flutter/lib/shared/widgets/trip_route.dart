import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// « Paris ✈ Cotonou ».
class TripRoute extends StatelessWidget {
  const TripRoute({super.key, required this.fromCity, required this.toCity, this.big = false});

  final String fromCity;
  final String toCity;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = (big ? AppTextStyles.h3 : AppTextStyles.label.copyWith(fontSize: 15)).copyWith(color: colors.text);
    return Row(
      children: [
        Flexible(child: Text(fromCity, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(Icons.flight, size: big ? 20 : 16, color: colors.primary),
        ),
        Flexible(child: Text(toCity, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
      ],
    );
  }
}
