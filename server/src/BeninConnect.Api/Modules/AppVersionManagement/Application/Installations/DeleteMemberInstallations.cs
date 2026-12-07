using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.AppVersionManagement.Application;

/// <summary>Compte supprimé : ses installations et ses relances sont effacées.</summary>
public sealed class DeleteMemberInstallations(IAppVersionsDb db) : IIntegrationEventHandler<MemberDeleted>
{
    public async Task Handle(MemberDeleted e, CancellationToken ct)
    {
        await db.Installations.Where(i => i.UserId == e.UserId).ExecuteDeleteAsync(ct);
        await db.Recipients.Where(r => r.UserId == e.UserId).ExecuteDeleteAsync(ct);
    }
}
