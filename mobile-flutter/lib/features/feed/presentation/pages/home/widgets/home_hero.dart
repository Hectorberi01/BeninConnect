import 'dart:math' as math;

import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/banners/domain/entities/home_banner.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/widgets/image_banner_card.dart';
import 'package:flutter/material.dart';

/// Bannières actives du tableau de bord, avec points de pagination ; rien si aucune.
class HomeHero extends StatefulWidget {
  const HomeHero({super.key, required this.banners, required this.voyagesEnabled});

  final List<HomeBanner> banners;
  final bool voyagesEnabled;

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero> {
  static const _gap = 12.0;
  PageController? _controller;
  double? _fraction;
  var _index = 0;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  PageController _controllerFor(double fraction) {
    if (_fraction != fraction) {
      _controller?.dispose();
      _controller = PageController(viewportFraction: fraction, initialPage: _index);
      _fraction = fraction;
    }
    return _controller!;
  }

  @override
  Widget build(BuildContext context) {
    final banners = widget.banners;
    if (banners.isEmpty) return const SizedBox.shrink();
    final colors = context.colors;
    final screen = MediaQuery.sizeOf(context).width;
    final width = math.min(screen, 640.0) - 32;
    final count = banners.length;
    final index = _index.clamp(0, count - 1);

    return Column(
      children: [
        SizedBox(
          height: width * 9 / 16,
          child: PageView.builder(
            controller: _controllerFor((width + _gap) / screen),
            padEnds: false,
            itemCount: count,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => Padding(
              padding: EdgeInsets.only(left: i == 0 ? 16 : _gap / 2, right: _gap / 2),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ImageBannerCard(banner: banners[i], width: width, voyagesEnabled: widget.voyagesEnabled),
              ),
            ),
          ),
        ),
        if (count > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < count; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == index ? 18 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: i == index ? colors.primary : colors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
