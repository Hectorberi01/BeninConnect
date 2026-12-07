import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/features/services/presentation/controllers/my_provider_controller.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/features/services/presentation/pages/services/logic/nearby_providers_provider.dart';
import 'package:beninconnect/features/services/presentation/pages/services/logic/services_city_controller.dart';
import 'package:beninconnect/features/services/presentation/pages/services/widgets/category_strip.dart';
import 'package:beninconnect/features/services/presentation/pages/services/widgets/offer_banner.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/city_field.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:beninconnect/shared/widgets/provider_card_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/search_field.dart';
import 'package:beninconnect/shared/widgets/section_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Accueil Services : recherche, proposer un service, catégories, prestataires près de la ville.
class ServicesPage extends ConsumerStatefulWidget {
  const ServicesPage({super.key});

  @override
  ConsumerState<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends ConsumerState<ServicesPage> {
  final _search = TextEditingController();
  late final _city = TextEditingController(
    text: Places.matchCity(ref.read(currentUserProvider)?.city)?.name ?? '',
  );

  @override
  void initState() {
    super.initState();
    _city.addListener(() => ref.read(servicesCityControllerProvider.notifier).setText(_city.text));
  }

  @override
  void dispose() {
    _search.dispose();
    _city.dispose();
    super.dispose();
  }

  void _openSearch({String? categoryId, String? query}) {
    final city = ref.read(servicesCityControllerProvider);
    context.push(
      AppRoutes.serviceSearch(categoryId: categoryId, query: query, city: city?.name, country: city?.country),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final city = ref.watch(servicesCityControllerProvider);
    final categories = ref.watch(serviceCategoriesProvider).value ?? const [];
    final info = ref.watch(servicesInfoProvider).value;
    final hasProfile = ref.watch(myProviderControllerProvider).value != null;
    final nearby = ref.watch(nearbyProvidersProvider(city));
    final query = _search.text.trim();

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            ScreenHeader(
              title: 'Services',
              subtitle: 'Trouvez un prestataire de la communauté',
              actions: [
                IconButton(
                  tooltip: 'Prestataires favoris',
                  icon: const Icon(Icons.favorite_border),
                  onPressed: () => context.push(AppRoutes.serviceFavorites),
                ),
                IconButton(
                  tooltip: 'Mes demandes',
                  icon: Icon(Icons.assignment_outlined, color: colors.primary),
                  onPressed: () => context.push(AppRoutes.serviceRequests()),
                ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref
                    ..invalidate(serviceCategoriesProvider)
                    ..invalidate(nearbyProvidersProvider(city));
                  try {
                    await ref.read(nearbyProvidersProvider(city).future);
                  } catch (_) {
                    // L'erreur s'affiche dans la liste.
                  }
                },
                child: ListView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 32),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SearchField(
                            controller: _search,
                            placeholder: 'Coiffure, ménage, traiteur…',
                            onChanged: (_) => setState(() {}),
                          ),
                          if (query.length > 1) ...[
                            const SizedBox(height: 8),
                            AppButton(
                              label: 'Rechercher « $query »',
                              kind: AppButtonKind.secondary,
                              small: true,
                              onPressed: () => _openSearch(query: query),
                            ),
                          ],
                          const SizedBox(height: 12),
                          ListenableBuilder(
                            listenable: _city,
                            builder: (context, _) => CityField(
                              controller: _city,
                              label: 'Près de',
                              placeholder: 'Toutes les villes',
                              hint: _city.text.trim().isNotEmpty && Places.matchCity(_city.text) == null
                                  ? 'Ville non reconnue : choisissez une suggestion.'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OfferBanner(hasProfile: hasProfile, onTap: () => context.push(AppRoutes.providerSpace)),
                    SectionTitle(title: 'Catégories', actionLabel: 'Tout voir', onAction: _openSearch),
                    CategoryStrip(categories: categories, onSelected: (c) => _openSearch(categoryId: c.id)),
                    SectionTitle(
                      title: city == null ? 'Services disponibles' : 'Services près de ${city.name}',
                      actionLabel: 'Voir tout',
                      onAction: _openSearch,
                    ),
                    switch (nearby) {
                      AsyncData(:final value) when value.isEmpty => EmptyStateView(
                          icon: Icons.person_search_outlined,
                          title: 'Pas encore de prestataire ici',
                          message: 'Élargissez la zone ou proposez vos propres services.',
                          actionLabel: 'Chercher partout',
                          onAction: _city.clear,
                        ),
                      AsyncData(:final value) => Column(
                          children: [for (final p in value) ProviderCardView(key: ValueKey(p.id), provider: p)],
                        ),
                      AsyncError() => const EmptyStateView(
                          icon: Icons.cloud_off_outlined,
                          title: 'Chargement impossible',
                          message: 'Tirez vers le bas pour réessayer.',
                        ),
                      _ => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
                    },
                    if (info != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: NoticeBox(icon: Icons.handshake_outlined, text: info.intermediation),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
