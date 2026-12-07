using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

public sealed record GetAdminAccountsQuery : IQuery<IReadOnlyList<AdminAccountDto>>;

/// <summary>TargetId : actions sur un élément précis (ex. un membre).</summary>
public sealed record GetAuditQuery(string? Search, int Skip = 0, int Take = 50, Guid? TargetId = null) : IQuery<PagedResult<AuditEntryDto>>;
