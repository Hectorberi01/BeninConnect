import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/presentation/controllers/event_updates_controller.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Participer / Inscrit / Complet ; small : version des cartes.
class ParticipationButton extends ConsumerWidget {
  const ParticipationButton({super.key, required this.event, this.small = false});

  final CommunityEvent event;
  final bool small;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider)?.id;
    if (me == null) return const SizedBox.shrink();
    ref.watch(eventUpdatesControllerProvider);
    final controller = ref.read(eventUpdatesControllerProvider.notifier);
    final participating = event.isParticipating(me);
    final full = event.isFull && !participating;
    final label = participating
        ? (small ? 'Inscrit' : 'Inscrit · Annuler ma participation')
        : full
            ? (small ? 'Complet' : 'Événement complet')
            : (small ? 'Participer' : "Participer à l'événement");

    return AppButton(
      label: label,
      small: small,
      kind: participating ? AppButtonKind.secondary : AppButtonKind.primary,
      icon: participating ? Icons.check : full ? Icons.block : Icons.event_available,
      loading: controller.isBusy(event.id),
      onPressed: full
          ? null
          : () async {
              final outcome = await controller.toggle(event);
              if (outcome != null) {
                AppToast.show(outcome.message, kind: outcome.isSuccess ? ToastKind.success : ToastKind.error);
              }
            },
    );
  }
}
