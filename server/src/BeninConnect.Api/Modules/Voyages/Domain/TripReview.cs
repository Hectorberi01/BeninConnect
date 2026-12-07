using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Domain.DomainErrors;
using BeninConnect.Shared.Domain.DomainEvents;

namespace BeninConnect.Modules.Voyages.Domain;

/// <summary>Avis après une livraison : un par côté et par réservation.</summary>
public sealed class TripReview : IRaisesDomainEvents
{
    private readonly DomainEventList _domainEvents = new();

    private TripReview()
    {
    }

    public Guid Id { get; private set; }
    public Guid BookingId { get; private set; }
    public Guid TripId { get; private set; }
    public Guid AuthorId { get; private set; }
    public Guid TargetId { get; private set; }

    /// <summary>Vrai : avis de l'expéditeur sur le voyageur.</summary>
    public bool AboutTraveler { get; private set; }

    public int Rating { get; private set; }
    public string? Comment { get; private set; }
    public DateTimeOffset CreatedAt { get; private set; }
    public bool IsHidden { get; private set; }
    public string? HiddenReason { get; private set; }
    public int ReportCount { get; private set; }

    public static TripReview Create(Booking booking, Guid authorId, int rating, string? comment, DateTimeOffset now)
    {
        if (authorId != booking.SenderId && authorId != booking.TravelerId)
        {
            throw new ActionNotAllowedException("Seuls l'expéditeur et le voyageur notent cette livraison.");
        }

        if (booking.Status != BookingStatus.Delivered)
        {
            throw new DomainException("Les avis s'ouvrent une fois la livraison confirmée.");
        }

        if (rating is < 1 or > 5)
        {
            throw new DomainException("Note : de 1 à 5.");
        }

        var aboutTraveler = authorId == booking.SenderId;
        var review = new TripReview
        {
            Id = Guid.CreateVersion7(now),
            BookingId = booking.Id,
            TripId = booking.TripId,
            AuthorId = authorId,
            TargetId = aboutTraveler ? booking.TravelerId : booking.SenderId,
            AboutTraveler = aboutTraveler,
            Rating = rating,
            Comment = VoyageRules.OptionalText(comment, 500, "Commentaire"),
            CreatedAt = now
        };
        review._domainEvents.Raise(new TripReviewPosted(review));
        return review;
    }

    public bool HasDomainEvents() => _domainEvents.Any();

    public IReadOnlyList<IDomainEvent> PullDomainEvents() => _domainEvents.Pull();

    public void AddReport()
    {
        ReportCount++;
        if (ReportCount >= VoyageRules.ReportThreshold)
        {
            IsHidden = true;
            HiddenReason ??= "Signalements";
        }
    }

    public void Hide(string reason)
    {
        IsHidden = true;
        HiddenReason = VoyageRules.Reason(reason);
    }

    public void Show()
    {
        IsHidden = false;
        HiddenReason = null;
        ReportCount = 0;
    }
}
