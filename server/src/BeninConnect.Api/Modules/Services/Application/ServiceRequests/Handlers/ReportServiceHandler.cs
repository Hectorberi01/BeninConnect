using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Modules.Services.Domain.Reviews;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Application.ServiceRequests.Handlers;

/// <summary>Un signalement par membre et par cible ; au seuil, la cible est masquée en attendant la revue.</summary>
public sealed class ReportServiceHandler(IServicesDb db, ICurrentUser me, TimeProvider clock, OwnContentCheck ownContent, ServicesConfiguration servicesConfig, ProviderStats providerStats) : IRequestHandler<ReportServiceCommand, CountDto>
{
    public async Task<CountDto> Handle(ReportServiceCommand r, CancellationToken ct)
    {
        if (await db.Reports.AnyAsync(x => x.TargetType == r.TargetType && x.TargetId == r.TargetId && x.AuthorId == me.Id, ct))
        {
            throw new ConflictException("Vous avez déjà signalé ce contenu.");
        }

        var report = ServiceReport.Create(r.TargetType, r.TargetId, me.Id, r.Reason, clock.GetUtcNow());
        var threshold = (await servicesConfig.SettingsAsync(ct)).ReportThreshold;
        int count;
        switch (r.TargetType)
        {
            case ReportTarget.Profile:
                var profile = await db.Providers.FirstOrDefaultAsync(p => p.Id == r.TargetId, ct) ?? throw new NotFoundException("Prestataire");
                ownContent.NotOwn(profile.UserId);
                profile.AddReport(threshold);
                count = profile.ReportCount;
                break;
            case ReportTarget.Offering:
                var offering = await db.Offerings.FirstOrDefaultAsync(o => o.Id == r.TargetId, ct) ?? throw new NotFoundException("Offre");
                ownContent.NotOwn((await db.Providers.AsNoTracking().FirstAsync(p => p.Id == offering.ProviderId, ct)).UserId);
                offering.AddReport(threshold);
                count = offering.ReportCount;
                break;
            default:
                var review = await db.Reviews.FirstOrDefaultAsync(x => x.Id == r.TargetId && x.Status == ReviewStatus.Published, ct)
                             ?? throw new NotFoundException("Avis");
                ownContent.NotOwn(review.AuthorId);
                var hidden = review.AddReport(threshold);
                count = review.ReportCount;
                db.Reports.Add(report);
                await db.SaveChangesAsync(ct);
                if (hidden)
                {
                    await providerStats.RefreshRatingAsync(review.ProviderId, ct);
                    await db.SaveChangesAsync(ct);
                }

                return new CountDto(count);
        }

        db.Reports.Add(report);
        await db.SaveChangesAsync(ct);
        return new CountDto(count);
    }
}
