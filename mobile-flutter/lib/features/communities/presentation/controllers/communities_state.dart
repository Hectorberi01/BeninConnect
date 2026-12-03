import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// Communautés, demandes en attente et catégories, partagées par les écrans.
class CommunitiesState {
  const CommunitiesState({
    this.status = LoadStatus.loading,
    this.communities = const [],
    this.pendingIds = const {},
    this.categories = const [],
    this.busyIds = const {},
    this.errorMessage,
  });

  final LoadStatus status;
  final List<Community> communities;

  /// Communautés privées où une demande est en attente.
  final Set<String> pendingIds;
  final List<String> categories;

  /// Communautés dont l'adhésion est en cours de modification.
  final Set<String> busyIds;
  final String? errorMessage;

  CommunitiesState copyWith({
    LoadStatus? status,
    List<Community>? communities,
    Set<String>? pendingIds,
    List<String>? categories,
    Set<String>? busyIds,
    String? errorMessage,
  }) {
    return CommunitiesState(
      status: status ?? this.status,
      communities: communities ?? this.communities,
      pendingIds: pendingIds ?? this.pendingIds,
      categories: categories ?? this.categories,
      busyIds: busyIds ?? this.busyIds,
      errorMessage: errorMessage,
    );
  }
}
