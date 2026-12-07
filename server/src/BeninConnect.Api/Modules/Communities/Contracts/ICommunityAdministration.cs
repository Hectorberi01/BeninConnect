using BeninConnect.Modules.Communities.Contracts.Dtos;

namespace BeninConnect.Modules.Communities.Contracts;

/// <summary>Console : statistiques, export, suppression par la modération.</summary>
public interface ICommunityAdministration
{
    Task<IReadOnlyDictionary<Guid, int>> CountMembershipsByUserAsync(CancellationToken ct);

    /// <summary>Suppression par la modération ; retourne le nom. Publie CommunityDeleted.</summary>
    Task<string> DeleteAsync(Guid communityId, CancellationToken ct);

    Task<CommunityStats> GetStatsAsync(CancellationToken ct);

    Task<IReadOnlyList<CommunityExportRow>> GetExportRowsAsync(CancellationToken ct);
}
