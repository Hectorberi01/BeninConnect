using BeninConnect.Modules.Moderation.Contracts;
using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Modules.Moderation.Infrastructure.Persistence;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Moderation.Contracts.Dtos;
using BeninConnect.Modules.Moderation.Domain.Reports;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Moderation.Infrastructure;

public sealed class ModerationModuleService(ModerationDbContext db) : IModerationModule, IModuleStatistics
{
    public async Task<IReadOnlyDictionary<Guid, int>> CountReportsAsync(ReportTarget target, IReadOnlyCollection<Guid> targetIds, CancellationToken ct)
    {
        var type = ToDomain(target);
        return await db.Reports.AsNoTracking().Where(r => r.TargetType == type && targetIds.Contains(r.TargetId))
            .GroupBy(r => r.TargetId).Select(g => new { g.Key, Count = g.Count() }).ToDictionaryAsync(x => x.Key, x => x.Count, ct);
    }

    public async Task<IReadOnlyList<Guid>> GetOpenTargetIdsAsync(ReportTarget target, CancellationToken ct)
    {
        var type = ToDomain(target);
        return await db.Reports.AsNoTracking().Where(r => r.TargetType == type && r.Status == ReportStatus.Open).Select(r => r.TargetId).Distinct().ToListAsync(ct);
    }

    public async Task<IReadOnlyList<MemberReport>> GetReportsAboutMemberAsync(Guid userId, int take, CancellationToken ct) =>
        (await db.Reports.AsNoTracking().Where(r => r.TargetType == ReportTargetType.User && r.TargetId == userId)
            .OrderByDescending(r => r.CreatedAt).Take(take).ToListAsync(ct))
        .Select(r => new MemberReport(r.Id, r.ReporterId, r.Reason.ToString(), r.Status.ToString(), r.Details, r.CreatedAt)).ToList();

    public Task<int> CountReportsFiledByAsync(Guid userId, CancellationToken ct) => db.Reports.CountAsync(r => r.ReporterId == userId, ct);

    public Task<int> CountOpenAsync(CancellationToken ct) => db.Reports.CountAsync(r => r.Status == ReportStatus.Open, ct);

    /// <summary>Cible du contrat vers celle du domaine (mêmes noms).</summary>
    private static ReportTargetType ToDomain(ReportTarget target) => Enum.Parse<ReportTargetType>(target.ToString());

    public async Task<IReadOnlyList<LabelCount>> CountTablesAsync(CancellationToken ct) => [new("Signalements", await db.Reports.CountAsync(ct))];
}
