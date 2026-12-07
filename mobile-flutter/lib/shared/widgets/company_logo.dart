import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Logo de l'entreprise, ou pictogramme mallette.
class CompanyLogo extends StatelessWidget {
  const CompanyLogo({super.key, required this.logoUrl, this.size = 44});

  final String? logoUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final placeholder = Icon(Icons.work_outline, size: size / 2, color: colors.primary);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: colors.primaryLight, borderRadius: BorderRadius.circular(size / 4)),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: logoUrl == null
          ? placeholder
          : CachedNetworkImage(
              imageUrl: logoUrl!,
              fit: BoxFit.contain,
              errorWidget: (_, _, _) => placeholder,
            ),
    );
  }
}
