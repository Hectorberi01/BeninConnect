using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Offer;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs;

/// <summary>Décision de la console sur une offre (masquer, rétablir) : signalements traités, journal d'audit.</summary>
public sealed class JobOfferDecisions(IJobsDb db, IAdminSession admin, AdminJobOfferViews offerViews)
{
    public async Task<AdminJobOfferDto> DecideAsync(Guid id, Action<JobOffer> decide, string action, CancellationToken ct)
    {
        var offer = await db.Offers.FirstOrDefaultAsync(o => o.Id == id, ct) ?? throw new NotFoundException("Offre");
        decide(offer);
        foreach (var report in await db.Reports.Where(r => r.OfferId == id && !r.Handled).ToListAsync(ct))
        {
            report.MarkHandled();
        }

        await db.SaveChangesAsync(ct);
        await admin.LogAsync(action, "JobOffer", offer.Id, $"{offer.Title} — {offer.SourceLabel}", ct);
        return (await offerViews.DescribeAsync([offer], ct))[0];
    }
}
