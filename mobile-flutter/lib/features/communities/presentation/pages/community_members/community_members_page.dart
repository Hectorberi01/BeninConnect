import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_members/logic/community_members_controller.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_members/widgets/community_members_list.dart';
import 'package:beninconnect/shared/models/load_status.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/search_field.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tous les membres d'une communauté, avec recherche.
class CommunityMembersPage extends ConsumerStatefulWidget {
  const CommunityMembersPage({super.key, required this.communityId});

  final String communityId;

  @override
  ConsumerState<CommunityMembersPage> createState() => _CommunityMembersPageState();
}

class _CommunityMembersPageState extends ConsumerState<CommunityMembersPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = communityMembersControllerProvider(widget.communityId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final name = state.communityName;

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            ScreenHeader(title: name == null ? 'Membres' : 'Membres · $name'),
            Expanded(
              child: switch (state.status) {
                LoadStatus.loading => const LoadingView(),
                LoadStatus.failure => Center(
                    child: ErrorStateView(message: state.errorMessage ?? '', onRetry: controller.load),
                  ),
                LoadStatus.ready => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: SearchField(
                          controller: _search,
                          placeholder: 'Rechercher un membre',
                          onChanged: controller.setSearch,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: MutedText(DateFormatter.plural(state.members.length, 'membre')),
                      ),
                      Expanded(
                        child: CommunityMembersList(
                          members: state.visibleMembers,
                          onMemberTap: (member) => context.push(AppRoutes.user(member.user.id)),
                        ),
                      ),
                    ],
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
