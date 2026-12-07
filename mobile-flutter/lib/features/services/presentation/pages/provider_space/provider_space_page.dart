import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/core/ui/outcome_toast.dart';
import 'package:beninconnect/features/services/domain/entities/my_provider.dart';
import 'package:beninconnect/features/services/domain/entities/provider_status.dart';
import 'package:beninconnect/features/services/domain/entities/service_offering.dart';
import 'package:beninconnect/features/services/presentation/controllers/my_provider_controller.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_space/logic/document_upload_flow.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_space/widgets/my_offering_tile.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_space/widgets/provider_document_row.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_space/widgets/provider_intro.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_space/widgets/provider_status_card.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_space/widgets/tax_notice.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_list_row.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/section_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Espace prestataire : présentation (sans profil) ou statut, offres, justificatifs, demandes reçues.
class ProviderSpacePage extends ConsumerWidget {
  const ProviderSpacePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myProviderControllerProvider);
    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Mon espace prestataire'),
            Expanded(
              child: switch (mine) {
                AsyncData(value: final provider?) => _ProviderSpace(provider: provider),
                AsyncData() => ProviderIntro(onStart: () => context.push(AppRoutes.providerProfile)),
                AsyncError(:final error) => Center(
                    child: ErrorStateView(
                      message: AppException.messageOf(error),
                      onRetry: () => ref.invalidate(myProviderControllerProvider),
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

class _ProviderSpace extends ConsumerStatefulWidget {
  const _ProviderSpace({required this.provider});

  final MyProvider provider;

  @override
  ConsumerState<_ProviderSpace> createState() => _ProviderSpaceState();
}

class _ProviderSpaceState extends ConsumerState<_ProviderSpace> {
  var _submitting = false;
  var _uploading = false;

  MyProviderController get _controller => ref.read(myProviderControllerProvider.notifier);

  Future<void> _submit() async {
    setState(() => _submitting = true);
    showOutcome(await _controller.submit());
    if (mounted) setState(() => _submitting = false);
  }

  Future<void> _deleteOffering(ServiceOffering offering) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Supprimer cette offre ?',
      message: offering.title,
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (confirmed) showOutcome(await _controller.deleteOffering(offering.id));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;
    final active = p.status == ProviderStatus.active;
    return RefreshIndicator(
      onRefresh: () => ref.refresh(myProviderControllerProvider.future),
      child: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 32),
        children: [
          ProviderStatusCard(
            provider: p,
            submitting: _submitting,
            onEdit: () => context.push(AppRoutes.providerProfile),
            onSubmit: _submit,
          ),
          AppCard(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                AppListRow(
                  icon: Icons.move_to_inbox_outlined,
                  label: 'Demandes reçues',
                  last: !active,
                  onTap: () => context.push(AppRoutes.serviceRequests(received: true)),
                ),
                if (active)
                  AppListRow(
                    icon: Icons.visibility_outlined,
                    label: 'Voir ma fiche publique',
                    last: true,
                    onTap: () => context.push(AppRoutes.serviceProvider(p.id)),
                  ),
              ],
            ),
          ),
          SectionTitle(
            title: 'Mes offres (${p.offerings.length})',
            actionLabel: 'Ajouter',
            onAction: () => context.push(AppRoutes.offering()),
          ),
          if (p.offerings.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: MutedText('Ajoutez au moins une offre pour être visible.'),
            ),
          for (final o in p.offerings)
            MyOfferingTile(
              key: ValueKey(o.id),
              offering: o,
              onTap: () => context.push(AppRoutes.offering(id: o.id)),
              onDelete: () => _deleteOffering(o),
            ),
          SectionTitle(
            title: 'Vérification',
            actionLabel: 'Envoyer',
            onAction: () => DocumentUploadFlow.open(
              context,
              ref,
              onUploading: (busy) {
                if (mounted) setState(() => _uploading = busy);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const MutedText(
                  'Pièce d’identité : badge « Identité vérifiée ». Diplôme ou inscription au registre, avec votre '
                  'SIRET ou IFU : badge « Pro vérifié ». Vos documents ne sont vus que par l’équipe.',
                ),
                for (final d in p.documents)
                  ProviderDocumentRow(
                    key: ValueKey(d.id),
                    document: d,
                    onRemove: () async => showOutcome(await _controller.deleteDocument(d.id)),
                  ),
                if (_uploading) const Padding(padding: EdgeInsets.all(12), child: LoadingView(label: 'Envoi…')),
                const TaxNotice(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
