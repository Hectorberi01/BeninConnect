import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/features/services/presentation/pages/service_search/logic/service_search_args.dart';
import 'package:beninconnect/features/services/presentation/pages/service_search/logic/service_search_controller.dart';
import 'package:beninconnect/features/services/presentation/pages/service_search/widgets/service_filters_panel.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/provider_card_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Recherche de prestataires avec filtres et pagination.
class ServiceSearchPage extends ConsumerStatefulWidget {
  const ServiceSearchPage({super.key, required this.args});

  final ServiceSearchArgs args;

  @override
  ConsumerState<ServiceSearchPage> createState() => _ServiceSearchPageState();
}

class _ServiceSearchPageState extends ConsumerState<ServiceSearchPage> {
  static const _loadMoreThreshold = 400.0;
  late final _search = TextEditingController(text: widget.args.query ?? '');
  late final _city = TextEditingController(text: widget.args.city ?? '');

  @override
  void initState() {
    super.initState();
    _city.addListener(() => ref.read(serviceSearchControllerProvider(widget.args).notifier).setCityText(_city.text));
  }

  @override
  void dispose() {
    _search.dispose();
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = serviceSearchControllerProvider(widget.args);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final categories = ref.watch(serviceCategoriesProvider).value ?? const [];

    final header = ServiceFiltersPanel(
      filter: state.filter,
      categories: categories,
      search: _search,
      city: _city,
      controller: controller,
    );

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Prestataires'),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  final error = await controller.load();
                  if (error != null) AppToast.show(error, kind: ToastKind.error);
                },
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.metrics.extentAfter < _loadMoreThreshold) controller.loadMore();
                    return false;
                  },
                  child: ListView.builder(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 24),
                    itemCount: state.items.length + 2,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            header,
                            if (state.status == LoadStatus.ready)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                                child: MutedText(ServiceTexts.providerCount(state.total)),
                              ),
                          ],
                        );
                      }
                      if (index <= state.items.length) {
                        final p = state.items[index - 1];
                        return ProviderCardView(key: ValueKey(p.id), provider: p);
                      }
                      return switch (state.status) {
                        LoadStatus.loading => const Padding(
                            padding: EdgeInsets.all(24),
                            child: LoadingView(label: 'Recherche…'),
                          ),
                        LoadStatus.failure => ErrorStateView(message: state.errorMessage ?? '', onRetry: controller.load),
                        LoadStatus.ready when state.items.isEmpty => const EmptyStateView(
                            icon: Icons.person_search_outlined,
                            title: 'Aucun prestataire trouvé',
                            message: 'Élargissez la zone ou retirez des filtres.',
                          ),
                        LoadStatus.ready => Padding(
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: state.isLoadingMore ? const CircularProgressIndicator() : const SizedBox.shrink(),
                            ),
                          ),
                      };
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
