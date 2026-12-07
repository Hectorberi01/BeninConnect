using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Contracts.Events;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Jobs.Application.MemberJobs.EventHandlers;

/// <summary>Compte supprimé : favoris et signalements retirés.</summary>
public sealed class DeleteMemberJobData(IJobsDb db) : IIntegrationEventHandler<MemberDeleted>
{
    public async Task Handle(MemberDeleted e, CancellationToken ct)
    {
        await db.Favorites.Where(f => f.UserId == e.UserId).ExecuteDeleteAsync(ct);
        await db.Reports.Where(r => r.UserId == e.UserId).ExecuteDeleteAsync(ct);
    }
}
