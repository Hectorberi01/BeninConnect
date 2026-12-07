import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/media_resolver.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:io';

import 'package:flutter/material.dart';

/// Image de l'API (mise en cache) ou embarquée ; fond coloré pendant le chargement.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.semanticLabel,
  });

  final String? path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: context.colors.primaryLight,
      child: SizedBox(width: width, height: height),
    );
    return switch (MediaResolver.resolve(path)) {
      NetworkMedia(:final url) => CachedNetworkImage(
          imageUrl: url,
          fit: fit,
          width: width,
          height: height,
          httpHeaders: const {'ngrok-skip-browser-warning': '1'},
          placeholder: (_, _) => placeholder,
          errorWidget: (_, _, _) => placeholder,
        ),
      AssetMedia(:final assetPath) => Image.asset(
          assetPath,
          fit: fit,
          width: width,
          height: height,
          semanticLabel: semanticLabel,
          errorBuilder: (_, _, _) => placeholder,
        ),
      FileMedia(:final filePath) => Image.file(
          File(filePath),
          fit: fit,
          width: width,
          height: height,
          semanticLabel: semanticLabel,
          errorBuilder: (_, _, _) => placeholder,
        ),
      null => placeholder,
    };
  }
}
