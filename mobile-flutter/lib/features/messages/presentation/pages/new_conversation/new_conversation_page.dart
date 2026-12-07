import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversation_launcher.dart';
import 'package:beninconnect/features/messages/presentation/controllers/member_picker_filter.dart';
import 'package:beninconnect/features/users/presentation/controllers/user_search_provider.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/search_field.dart';
import 'package:beninconnect/shared/widgets/user_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Choix du membre à qui écrire.
class NewConversationPage extends ConsumerStatefulWidget {
  const NewConversationPage({super.key});

  @override
  ConsumerState<NewConversationPage> createState() => _NewConversationPageState();
}

class _NewConversationPageState extends ConsumerState<NewConversationPage> {
  final _search = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    if (me == null) return const SizedBox.shrink();
    final users = ref.watch(userSearchProvider(''));

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Nouvelle conversation'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SearchField(
                controller: _search,
                placeholder: 'Rechercher un membre',
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: switch (users) {
                AsyncData(:final value) => () {
                    final people = MemberPickerFilter.apply(value, query: _query, me: me.id);
                    if (people.isEmpty) {
                      return const EmptyStateView(icon: Icons.person_search_outlined, title: 'Aucun membre trouvé');
                    }
                    return ListView(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 16),
                      children: [
                        for (final user in people)
                          UserRow(
                            user: user,
                            subtitle: MemberPickerFilter.subtitleOf(user),
                            onTap: () => ConversationLauncher.withMember(context, ref, user.id, replace: true),
                          ),
                      ],
                    );
                  }(),
                AsyncError(:final error) => Center(
                    child: ErrorStateView(
                      message: AppException.messageOf(error),
                      onRetry: () => ref.invalidate(userSearchProvider('')),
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
