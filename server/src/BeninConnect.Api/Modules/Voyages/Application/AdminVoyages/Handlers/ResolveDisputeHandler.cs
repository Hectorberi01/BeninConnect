using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.AdminVoyages.Handlers;

public sealed class ResolveDisputeHandler(IVoyagesDb db, IAdminSession admin, TimeProvider clock, VoyageReportsCloser reportsCloser, AdminVoyageViews adminViews) : IRequestHandler<ResolveDisputeCommand, AdminBookingDto>
{
    public async Task<AdminBookingDto> Handle(ResolveDisputeCommand c, CancellationToken ct)
    {
        var tripId = await db.Bookings.Where(b => b.Id == c.BookingId).Select(b => (Guid?)b.TripId).FirstOrDefaultAsync(ct)
                     ?? throw new NotFoundException("Réservation");
        var trip = await db.Trips.Include(t => t.Bookings).FirstAsync(t => t.Id == tripId, ct);
        var booking = trip.Find(c.BookingId) ?? throw new NotFoundException("Réservation");
        booking.Resolve(c.Outcome, c.Note, clock.GetUtcNow());
        await reportsCloser.CloseReportsAsync(VoyageReportTarget.Booking, booking.Id, $"Litige tranché : {booking.ResolutionNote}", ct);
        var label = VoyagesFormat.Outcome(c.Outcome);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync($"Litige tranché ({label})", "Booking", booking.Id, booking.ResolutionNote ?? "", ct);

        return (await adminViews.BookingsAsync([booking], ct))[0];
    }
}
