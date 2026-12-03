import 'package:beninconnect/core/app_info/app_version_provider.dart';
import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Version installée, et mention de l'API de développement.
class SplashVersionLabel extends ConsumerWidget {
  const SplashVersionLabel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appVersionProvider).value;
    if (version == null) return const SizedBox.shrink();
    final suffix = AppConfig.isProduction ? '' : ' · API de développement';
    return Text(
      'Version $version$suffix',
      style: AppTextStyles.caption.copyWith(color: const Color(0xFFA7F3D0)),
    );
  }
}
