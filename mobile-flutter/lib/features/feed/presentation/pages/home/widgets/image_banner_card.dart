import 'package:beninconnect/features/banners/domain/entities/home_banner.dart';
import 'package:beninconnect/features/banners/domain/rules/banner_targets.dart';
import 'package:beninconnect/features/banners/presentation/controllers/banner_navigator.dart';
import 'package:beninconnect/features/banners/presentation/mappers/banner_icons.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/widgets/hero_chip.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';

/// Bannière de la console : image 16:9, lien facultatif, boutons blancs en bas (4 au plus).
class ImageBannerCard extends StatelessWidget {
  const ImageBannerCard({super.key, required this.banner, required this.width, required this.voyagesEnabled});

  final HomeBanner banner;
  final double width;
  final bool voyagesEnabled;

  @override
  Widget build(BuildContext context) {
    final target = banner.target;
    final open = target == null ? null : BannerTargets.resolve(target, voyagesEnabled: voyagesEnabled);
    final actions = [
      for (final a in banner.actions)
        if (BannerTargets.resolve(a.target, voyagesEnabled: voyagesEnabled) case final destination?)
          (action: a, destination: destination),
    ].take(4).toList();

    return Container(
      width: width,
      height: width * 9 / 16,
      decoration: BoxDecoration(color: const Color(0xFF087F5B), borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            label: banner.title,
            button: open != null,
            image: open == null,
            child: GestureDetector(
              onTap: open == null ? null : () => BannerNavigator.open(context, open),
              child: AppImage(path: banner.imagePath),
            ),
          ),
          if (actions.isNotEmpty)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Row(
                children: [
                  for (final (i, item) in actions.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: HeroChip(
                        icon: BannerIcons.of(item.action.icon),
                        label: item.action.label,
                        onTap: () => BannerNavigator.open(context, item.destination),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
