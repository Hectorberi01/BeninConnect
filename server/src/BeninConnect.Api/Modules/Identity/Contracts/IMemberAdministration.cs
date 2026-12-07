using BeninConnect.Modules.Identity.Contracts.Dtos;

namespace BeninConnect.Modules.Identity.Contracts;

/// <summary>Console : suspension, statistiques, export des membres.</summary>
public interface IMemberAdministration
{
    /// <summary>Suspension décidée par la modération ; retourne le nom du membre.</summary>
    Task<string> SuspendAsync(Guid userId, string reason, CancellationToken ct);

    Task<MemberStats> GetStatsAsync(DateTimeOffset since, CancellationToken ct);

    Task<IReadOnlyList<DateTimeOffset>> GetJoinDatesAsync(DateTimeOffset since, CancellationToken ct);

    Task<IReadOnlyList<MemberExportRow>> GetExportRowsAsync(CancellationToken ct);
}
