using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Voyages.Application.Bookings.Handlers;

/// <summary>Un signalement par membre et par cible ; un trajet ou un avis est masqué au seuil, en attendant la revue.</summary>
public sealed class ReportVoyageHandler(IVoyagesDb db, ICurrentUser me, TimeProvider clock, OwnContentCheck ownContent) : IRequestHandler<ReportVoyageCommand, CountDto>
{
    public async Task<CountDto> Handle(ReportVoyageCommand c, CancellationToken ct)
    {
        if (await db.Reports.AnyAsync(r => r.TargetType == c.TargetType && r.TargetId == c.TargetId && r.AuthorId == me.Id, ct))
        {
            throw new ConflictException("Vous avez déjà signalé ce contenu.");
        }

        var report = TripReport.Create(c.TargetType, c.TargetId, me.Id, c.Reason, clock.GetUtcNow());
        int count;
        switch (c.TargetType)
        {
            case VoyageReportTarget.Trip:
                var trip = await db.Trips.FirstOrDefaultAsync(t => t.Id == c.TargetId && t.HiddenReason != TripHiddenReason.Admin, ct)
                           ?? throw new NotFoundException("Trajet");
                ownContent.NotOwn(trip.TravelerId);
                trip.AddReport();
                count = trip.ReportCount;
                break;
            case VoyageReportTarget.Booking:
                var booking = await db.Bookings.FirstOrDefaultAsync(b => b.Id == c.TargetId && (b.SenderId == me.Id || b.TravelerId == me.Id), ct)
                              ?? throw new NotFoundException("Réservation");
                count = await db.Reports.CountAsync(r => r.TargetType == VoyageReportTarget.Booking && r.TargetId == booking.Id, ct) + 1;
                break;
            default:
                var review = await db.Reviews.FirstOrDefaultAsync(r => r.Id == c.TargetId && !r.IsHidden, ct) ?? throw new NotFoundException("Avis");
                ownContent.NotOwn(review.AuthorId);
                review.AddReport();
                count = review.ReportCount;
                break;
        }

        db.Reports.Add(report);
        await db.SaveChangesAsync(ct);
        return new CountDto(count);
    }
}
