using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Voyages.Application.Bookings.Handlers;

public sealed class ReviewBookingHandler(IVoyagesDb db, IMemberDirectory memberDirectory, ICurrentUser me, TimeProvider clock, BookingStore bookingStore) : IRequestHandler<ReviewBookingCommand, VoyageReviewDto>
{
    public async Task<VoyageReviewDto> Handle(ReviewBookingCommand c, CancellationToken ct)
    {
        var (_, booking) = await bookingStore.LoadAsync(c.Id, ct);
        if (await db.Reviews.AnyAsync(r => r.BookingId == booking.Id && r.AuthorId == me.Id, ct))
        {
            throw new ConflictException("Vous avez déjà laissé un avis pour cette livraison.");
        }

        var review = TripReview.Create(booking, me.Id, c.Rating, c.Comment, clock.GetUtcNow());
        db.Reviews.Add(review);
        await db.SaveChangesAsync(ct);
        var people = await VoyagesFormat.PeopleAsync(memberDirectory, [me.Id], ct);
        return new VoyageReviewDto(review.Id, VoyagesFormat.Person(people, me.Id), review.Rating, review.Comment, review.CreatedAt, review.AboutTraveler);
    }
}
