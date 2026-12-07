/// Avis vérifié (laissé après une prestation terminée).
class ServiceReview {
  const ServiceReview({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.createdAt,
    this.comment,
    this.updatedAt,
    this.providerReply,
  });

  final String id;
  final String authorName;
  final int rating;
  final String? comment;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Une seule réponse possible.
  final String? providerReply;
}
