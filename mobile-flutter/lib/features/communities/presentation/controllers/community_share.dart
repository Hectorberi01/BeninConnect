import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:share_plus/share_plus.dart';

/// Partage hors de l'app : invitation à rejoindre la communauté.
abstract final class CommunityShare {
  static String message(Community c) =>
      'Rejoins la communauté « ${c.name} » sur BéninConnect (${DateFormatter.plural(c.memberCount, 'membre')}).'
      '\n\n${AppConfig.siteUrl}/community/${c.id}';

  static Future<void> share(Community community) =>
      SharePlus.instance.share(ShareParams(text: message(community)));
}
