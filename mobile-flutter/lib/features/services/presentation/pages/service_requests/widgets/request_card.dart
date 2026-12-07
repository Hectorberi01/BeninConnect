import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/core/utils/external_links.dart';
import 'package:beninconnect/features/services/domain/entities/service_request_item.dart';
import 'package:beninconnect/features/services/domain/entities/service_request_status.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/features/services/presentation/pages/service_requests/logic/request_actions_flow.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Demande : offre, autre partie, statut, message, actions selon le rôle et l'état.
class RequestCard extends ConsumerWidget {
  const RequestCard({super.key, required this.request});

  final ServiceRequestItem request;

  static AppTagTone _tone(ServiceRequestStatus s) => switch (s) {
        ServiceRequestStatus.sent || ServiceRequestStatus.viewed => AppTagTone.warning,
        ServiceRequestStatus.accepted || ServiceRequestStatus.completed => AppTagTone.primary,
        _ => AppTagTone.neutral,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final r = request;
    final other = r.otherName;
    final accepted = r.status == ServiceRequestStatus.accepted;
    final details = [
      if (r.preferredDate case final date?) 'Le ${DateFormatter.longDate(date)}',
      ?r.city,
    ];
    final phone = r.providerPhone;

    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(
                initials: ServiceTexts.initials(other),
                color: colors.primary,
                imagePath: r.isProvider ? null : r.providerPhoto,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.offeringTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label.copyWith(fontSize: 15, color: colors.text),
                    ),
                    MutedText(
                      '${r.isProvider ? 'De $other' : other} · ${DateFormatter.relative(r.createdAt)}',
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              AppTag(label: r.status.label, tone: _tone(r.status)),
            ],
          ),
          const SizedBox(height: 8),
          Text(r.message, maxLines: 3, overflow: TextOverflow.ellipsis, style: AppTextStyles.body.copyWith(color: colors.text)),
          if (details.isNotEmpty) ...[const SizedBox(height: 4), MutedText(details.join(' · '))],
          if (r.declineReason case final reason?) ...[const SizedBox(height: 4), MutedText('Motif : $reason')],
          if (phone != null && !r.isProvider) ...[
            const SizedBox(height: 8),
            AppButton(
              label: 'Appeler $phone',
              kind: AppButtonKind.secondary,
              small: true,
              icon: Icons.phone,
              onPressed: () => ExternalLinks.call(phone),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (r.conversationId != null)
                AppButton(
                  label: 'Conversation',
                  kind: AppButtonKind.secondary,
                  small: true,
                  icon: Icons.chat_bubble_outline,
                  onPressed: () => RequestActionsFlow.openConversation(context, ref, r),
                ),
              if (r.isProvider && r.isOpen) ...[
                AppButton(
                  label: 'Accepter',
                  small: true,
                  icon: Icons.check,
                  onPressed: () => RequestActionsFlow.accept(ref, r),
                ),
                AppButton(
                  label: 'Refuser',
                  kind: AppButtonKind.secondary,
                  small: true,
                  onPressed: () => RequestActionsFlow.decline(context, ref, r),
                ),
              ],
              if (accepted)
                AppButton(
                  label: 'Prestation terminée',
                  small: true,
                  icon: Icons.done_all,
                  onPressed: () => RequestActionsFlow.complete(context, ref, r),
                ),
              if (!r.isProvider && (r.isOpen || accepted))
                AppButton(
                  label: 'Annuler',
                  kind: AppButtonKind.secondary,
                  small: true,
                  onPressed: () => RequestActionsFlow.cancel(context, ref, r),
                ),
              if (r.canReview)
                AppButton(
                  label: 'Laisser un avis',
                  small: true,
                  icon: Icons.star_outline,
                  onPressed: () => context.push(AppRoutes.serviceReview(requestId: r.id, provider: r.providerName)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
