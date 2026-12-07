using BeninConnect.Modules.Events.Contracts.Dtos;

namespace BeninConnect.Modules.Events.Contracts;

public interface IEventsModule
{
    Task<EventStats> GetStatsAsync(DateTimeOffset now, CancellationToken ct);

    /// <summary>Événements organisés ou suivis par un membre, les plus récents d'abord.</summary>
    Task<IReadOnlyList<MemberEvent>> GetMemberEventsAsync(Guid userId, int take, CancellationToken ct);

    Task<IReadOnlyDictionary<Guid, int>> CountByCommunityAsync(CancellationToken ct);

    Task<IReadOnlyList<EventExportRow>> GetExportRowsAsync(CancellationToken ct);
}
