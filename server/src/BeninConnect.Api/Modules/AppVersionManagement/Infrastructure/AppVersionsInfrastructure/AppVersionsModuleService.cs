using BeninConnect.Modules.AppVersionManagement.Infrastructure.Persistence;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.AppVersionManagement.Infrastructure;

public sealed class AppVersionsModuleService(AppVersionsDbContext db) : IModuleStatistics
{
    public async Task<IReadOnlyList<LabelCount>> CountTablesAsync(CancellationToken ct) =>
    [
        new("Installations de l'application", await db.Installations.CountAsync(ct)),
        new("Relances de mise à jour", await db.Campaigns.CountAsync(ct))
    ];
}
