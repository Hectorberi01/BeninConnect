using BeninConnect.Modules.Feed.Contracts.Dtos;

namespace BeninConnect.Modules.Feed.Contracts;

/// <summary>Compteurs et statistiques des publications (console).</summary>
public interface IFeedStatistics
{
    /// <summary>authorIds null : tous les auteurs.</summary>
    Task<IReadOnlyDictionary<Guid, int>> CountPostsByAuthorAsync(IReadOnlyCollection<Guid>? authorIds, CancellationToken ct);

    Task<IReadOnlyDictionary<Guid, int>> CountCommentsByAuthorAsync(IReadOnlyCollection<Guid>? authorIds, CancellationToken ct);

    Task<IReadOnlyDictionary<Guid, int>> CountPostsByCommunityAsync(CancellationToken ct);

    Task<FeedStats> GetStatsAsync(DateTimeOffset since, CancellationToken ct);

    Task<IReadOnlyList<DateTimeOffset>> GetCommentDatesAsync(DateTimeOffset since, CancellationToken ct);
}
