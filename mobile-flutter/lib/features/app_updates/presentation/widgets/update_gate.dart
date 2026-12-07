import 'package:beninconnect/features/app_updates/presentation/controllers/app_version_controller.dart';
import 'package:beninconnect/features/app_updates/presentation/controllers/update_banner_controller.dart';
import 'package:beninconnect/features/app_updates/presentation/widgets/update_available_banner.dart';
import 'package:beninconnect/features/app_updates/presentation/widgets/update_required_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Au-dessus de toute l'app : écran bloquant si la mise à jour est obligatoire, bandeau si elle est conseillée.
class UpdateGate extends ConsumerWidget {
  const UpdateGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(appVersionControllerProvider);
    if (status == null) return child;
    if (status.required) return UpdateRequiredView(status: status);
    final latest = status.latestVersion ?? '';
    final dismissed = ref.watch(updateBannerControllerProvider) == latest;
    if (!status.available || dismissed) return child;
    return Stack(
      children: [
        child,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: UpdateAvailableBanner(
            status: status,
            onDismiss: () => ref.read(updateBannerControllerProvider.notifier).dismiss(latest),
          ),
        ),
      ],
    );
  }
}
