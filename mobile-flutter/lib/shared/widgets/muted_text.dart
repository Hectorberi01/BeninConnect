import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Texte secondaire (légende grise).
class MutedText extends StatelessWidget {
  const MutedText(
    this.text, {
    super.key,
    this.style = AppTextStyles.caption,
    this.textAlign,
    this.maxLines,
    this.color,
  });

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;
  final int? maxLines;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: style.copyWith(color: color ?? context.colors.textSecondary),
    );
  }
}
