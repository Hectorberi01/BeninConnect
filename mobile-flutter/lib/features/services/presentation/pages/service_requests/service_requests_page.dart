import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/services/presentation/pages/service_requests/logic/service_requests_provider.dart';
import 'package:beninconnect/features/services/presentation/pages/service_requests/widgets/request_card.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Demandes envoyées (client) et reçues (prestataire).
class ServiceRequestsPage extends ConsumerStatefulWidget {
  const ServiceRequestsPage({super.key, this.received = false});

  final bool received;

  @override
  ConsumerState<ServiceRequestsPage> createState() => _ServiceRequestsPageState();
}

class _ServiceRequestsPageState extends ConsumerState<ServiceRequestsPage> {
  late var _received = widget.received;

  @override
  Widget build(BuildContext context) {
    final requests = ref.watch(serviceRequestsProvider(_received));
    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Mes demandes'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: SegmentedControl<bool>(
                value: _received,
                options: const [
                  SelectOption(value: false, label: 'Envoyées'),
                  SelectOption(value: true, label: 'Reçues'),
                ],
                onChanged: (value) => setState(() => _received = value),
              ),
            ),
            Expanded(
              child: switch (requests) {
                AsyncData(:final value) => RefreshIndicator(
                    onRefresh: () => ref.refresh(serviceRequestsProvider(_received).future),
                    child: ListView(
                      padding: EdgeInsets.only(top: 8, bottom: MediaQuery.paddingOf(context).bottom + 24),
                      children: [
                        if (value.isEmpty)
                          _received
                              ? const EmptyStateView(
                                  icon: Icons.inbox_outlined,
                                  title: 'Aucune demande reçue',
                                  message: 'Les demandes de vos clients arriveront ici.',
                                )
                              : EmptyStateView(
                                  icon: Icons.assignment_outlined,
                                  title: 'Aucune demande envoyée',
                                  message: 'Trouvez un prestataire et demandez un devis.',
                                  actionLabel: 'Trouver un prestataire',
                                  onAction: () => context.pushReplacement(AppRoutes.services),
                                ),
                        for (final r in value) RequestCard(key: ValueKey(r.id), request: r),
                      ],
                    ),
                  ),
                AsyncError(:final error) => Center(
                    child: ErrorStateView(
                      message: AppException.messageOf(error),
                      onRetry: () => ref.invalidate(serviceRequestsProvider(_received)),
                    ),
                  ),
                _ => const LoadingView(),
              },
            ),
          ],
        ),
      ),
    );
  }
}
