import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';

/// Sous-titre de l'en-tête : saisie, présence, dernière visite ou ville.
abstract final class ConversationStatus {
  /// highlighted : affiché en couleur (écrit, en ligne).
  static ({String text, bool highlighted}) of(ConversationSummary s, {required bool typing, required bool locked}) {
    if (s.other.isOfficial) return (text: 'Équipe BéninConnect · réponse sous 48 h', highlighted: false);
    if (locked) return (text: s.other.location, highlighted: false);
    if (typing) return (text: "en train d'écrire…", highlighted: true);
    if (s.otherOnline) return (text: 'En ligne', highlighted: true);
    if (s.otherLastSeenAt case final seen?) {
      return (text: 'Vu ${DateFormatter.relative(seen).toLowerCase()}', highlighted: false);
    }
    return (text: s.other.location, highlighted: false);
  }
}
