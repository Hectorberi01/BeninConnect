import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/external_links.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Rappel fiscal avec les liens utiles (texte fourni par le serveur).
class TaxNotice extends ConsumerWidget {
  const TaxNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(servicesInfoProvider).value;
    if (info == null) return const SizedBox.shrink();
    final colors = context.colors;
    final style = AppTextStyles.caption.copyWith(color: colors.textSecondary);
    return NoticeBox(
      icon: Icons.description_outlined,
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            TextSpan(text: '${info.taxNotice} '),
            for (final (i, link) in info.taxLinks.indexed) ...[
              if (i > 0) const TextSpan(text: ' · '),
              TextSpan(
                text: link.label,
                style: style.copyWith(decoration: TextDecoration.underline),
                recognizer: TapGestureRecognizer()..onTap = () => ExternalLinks.open(link.url),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
