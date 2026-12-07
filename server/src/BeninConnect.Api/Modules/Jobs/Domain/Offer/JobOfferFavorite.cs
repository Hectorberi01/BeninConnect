namespace BeninConnect.Modules.Jobs.Domain.Offer;

public sealed class JobOfferFavorite
{
    private JobOfferFavorite()
    {
    }

    public Guid UserId { get; private set; }
    public Guid OfferId { get; private set; }
    public DateTimeOffset CreatedAt { get; private set; }

    public static JobOfferFavorite Create(Guid userId, Guid offerId, DateTimeOffset now) => new() { UserId = userId, OfferId = offerId, CreatedAt = now };
}
