namespace BeninConnect.Modules.Jobs.Domain.Offer;

/// <summary>Signalement d'un membre (un par membre et par offre).</summary>
public sealed class JobOfferReport
{
    private JobOfferReport()
    {
    }

    public Guid Id { get; private set; }
    public Guid OfferId { get; private set; }
    public Guid UserId { get; private set; }
    public string Reason { get; private set; } = string.Empty;
    public DateTimeOffset CreatedAt { get; private set; }
    public bool Handled { get; private set; }

    public static JobOfferReport Create(Guid offerId, Guid userId, string reason, DateTimeOffset now) => new()
    {
        Id = Guid.CreateVersion7(now),
        OfferId = offerId,
        UserId = userId,
        Reason = JobText.Cut(reason, 500),
        CreatedAt = now
    };

    public void MarkHandled() => Handled = true;
}
