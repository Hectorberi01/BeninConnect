using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Services.Application.Background;

/// <summary>Membres encore présents dans ce module : mêmes colonnes que celles effacées par DeleteMemberServices.</summary>
public sealed class ServicesMemberReferences(IServicesDb db) : IMemberReferences
{
    public async Task<IReadOnlyCollection<Guid>> MemberIdsAsync(CancellationToken ct) =>
    [
        .. await db.Providers.Select(p => p.UserId).Distinct().ToListAsync(ct),
        .. await db.Reviews.Select(r => r.AuthorId).Distinct().ToListAsync(ct),
        .. await db.Requests.Select(r => r.ClientId).Distinct().ToListAsync(ct),
        .. await db.Favorites.Select(f => f.UserId).Distinct().ToListAsync(ct),
        .. await db.Reports.Select(r => r.AuthorId).Distinct().ToListAsync(ct)
    ];
}
