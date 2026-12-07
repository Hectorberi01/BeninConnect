using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.AppVersionManagement.Application;

/// <summary>Membres encore présents dans ce module : mêmes colonnes que celles effacées par DeleteMemberInstallations.</summary>
public sealed class AppVersionsMemberReferences(IAppVersionsDb db) : IMemberReferences
{
    public async Task<IReadOnlyCollection<Guid>> MemberIdsAsync(CancellationToken ct) =>
    [
        .. await db.Installations.Where(i => i.UserId != null).Select(i => i.UserId!.Value).Distinct().ToListAsync(ct),
        .. await db.Recipients.Select(r => r.UserId).Distinct().ToListAsync(ct)
    ];
}
