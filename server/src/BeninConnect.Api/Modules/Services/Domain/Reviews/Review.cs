using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Domain.DomainErrors;
using BeninConnect.Shared.Domain.DomainEvents;

namespace BeninConnect.Modules.Services.Domain.Reviews;

/// <summary>Avis vérifié : seulement après une demande terminée, un par demande.</summary>
public sealed class Review : IRaisesDomainEvents
{
    private readonly DomainEventList _domainEvents = new();

    public Guid Id { get; private set; }
    public Guid RequestId { get; private set; }
    public Guid ProviderId { get; private set; }
    public Guid AuthorId { get; private set; }
    public int Rating { get; private set; }
    public string? Comment { get; private set; }
    public DateTimeOffset CreatedAt { get; private set; }
    public DateTimeOffset? UpdatedAt { get; private set; }
    public string? ProviderReply { get; private set; }
    public DateTimeOffset? RepliedAt { get; private set; }
    public ReviewStatus Status { get; private set; }
    public HiddenReason HiddenReason { get; private set; }

    /// <summary>Motif documenté de masquage (obligatoire : un avis négatif n'est jamais retiré sans motif).</summary>
    public string? ModerationNote { get; private set; }
    public int ReportCount { get; private set; }
    public bool NeedsReview => HiddenReason == HiddenReason.Reports;

    private Review() { }
    public static Review Create(
        ServiceRequest request, 
        Guid authorId, 
        int rating, 
        string? comment, 
        DateTimeOffset now)
    {
        if (authorId != request.ClientId)
        {
            throw new ActionNotAllowedException(authorId == request.ProviderUserId
                ? "Vous ne pouvez pas noter vos propres services."
                : "Seul le client de cette demande peut laisser un avis.");
        }

        if (request.Status != RequestStatus.Completed)
        {
            throw new DomainException("Vous pourrez laisser un avis quand la prestation sera marquée comme terminée.");
        }

        var review = new Review
        {
            Id = Guid.CreateVersion7(now), 
            RequestId = request.Id, 
            ProviderId = request.ProviderId, 
            AuthorId = authorId, 
            CreatedAt = now,
            Status = ReviewStatus.Published
        };
        review.SetContent(rating, comment);
        review._domainEvents.Raise(new ReviewPosted(review, request.ProviderUserId));
        return review;
    }

    public bool HasDomainEvents() => _domainEvents.Any();

    public IReadOnlyList<IDomainEvent> PullDomainEvents() => _domainEvents.Pull();

    /// <summary>Modifiable par son auteur pendant 7 jours.</summary>
    public void Edit(Guid authorId, int rating, string? comment, DateTimeOffset now)
    {
        if (authorId != AuthorId)
        {
            throw new ActionNotAllowedException("Seul l'auteur peut modifier cet avis.");
        }

        if (now > CreatedAt.AddDays(ServiceRules.ReviewEditDays))
        {
            throw new DomainException($"Un avis n'est plus modifiable après {ServiceRules.ReviewEditDays} jours.");
        }

        SetContent(rating, comment);
        UpdatedAt = now;
    }

    /// <summary>Une seule réponse du prestataire.</summary>
    public void Reply(string reply, DateTimeOffset now)
    {
        if (ProviderReply is not null)
        {
            throw new DomainException("Vous avez déjà répondu à cet avis.");
        }

        var text = (reply ?? string.Empty).Trim();
        if (text.Length is < 2 or > 1000)
        {
            throw new DomainException("Votre réponse : 2 à 1 000 caractères.");
        }

        (ProviderReply, RepliedAt) = (text, now);
    }

    public bool AddReport(int threshold)
    {
        ReportCount++;
        if (Status == ReviewStatus.Hidden || ReportCount < Math.Max(1, threshold))
        {
            return false;
        }

        (Status, HiddenReason) = (ReviewStatus.Hidden, HiddenReason.Reports);
        return true;
    }

    public void Hide(string reason)
    {
        var note = (reason ?? string.Empty).Trim();
        if (note.Length < 10)
        {
            throw new DomainException("Motif de modération obligatoire (10 caractères au moins) : il reste attaché à l'avis.");
        }

        (Status, HiddenReason, ModerationNote) = (ReviewStatus.Hidden, HiddenReason.Admin, ServiceRules.Clean(note, 500));
    }

    public void Show() => (Status, HiddenReason, ModerationNote, ReportCount) = (ReviewStatus.Published, HiddenReason.None, null, 0);

    private void SetContent(int rating, string? comment)
    {
        if (rating is < 1 or > 5)
        {
            throw new DomainException("Note : de 1 à 5 étoiles.");
        }

        var text = ServiceRules.CleanOrNull(comment, 2000);
        Rating = rating;
        Comment = text;
    }
}
