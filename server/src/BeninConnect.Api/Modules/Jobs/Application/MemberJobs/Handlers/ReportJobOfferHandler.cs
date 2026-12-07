using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Jobs.Application;

/// <summary>Un signalement par membre ; au seuil, l'offre est masquée en attendant la revue.</summary>
public sealed class ReportJobOfferHandler(IJobsDb db, ICurrentUser me, TimeProvider clock) : IRequestHandler<ReportJobOfferCommand, CountDto>
{
    public async Task<CountDto> Handle(ReportJobOfferCommand r, CancellationToken ct)
    {
        var offer = await db.Offers.FirstOrDefaultAsync(o => o.Id == r.Id && o.Status != JobOfferStatus.Hidden, ct) ?? throw new NotFoundException("Offre");
        if (await db.Reports.AnyAsync(x => x.OfferId == offer.Id && x.UserId == me.Id, ct))
        {
            throw new ConflictException("Vous avez déjà signalé cette offre.");
        }

        var settings = await db.Settings.AsNoTracking().FirstOrDefaultAsync(ct) ?? JobSettings.CreateDefault();
        db.Reports.Add(JobOfferReport.Create(offer.Id, me.Id, r.Reason, clock.GetUtcNow()));
        offer.AddReport(settings.ReportThreshold);
        await db.SaveChangesAsync(ct);
        return new CountDto(offer.ReportCount);
    }
}
