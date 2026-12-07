import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/features/events/domain/entities/community_event.dart';
import 'package:beninconnect/features/events/domain/rules/event_texts.dart';
import 'package:share_plus/share_plus.dart';

/// Partage hors de l'app : lien public de l'événement.
abstract final class EventShare {
  static Future<void> share(CommunityEvent event) => SharePlus.instance.share(
        ShareParams(text: EventTexts.shareMessage(event, '${AppConfig.siteUrl}/events/${event.id}')),
      );
}
