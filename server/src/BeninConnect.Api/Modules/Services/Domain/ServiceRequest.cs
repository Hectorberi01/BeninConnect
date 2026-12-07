using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Domain.DomainErrors;
using BeninConnect.Shared.Domain.DomainEvents;

namespace BeninConnect.Modules.Services.Domain;

/// <summary>Demande de contact ou de devis d'un membre vers un prestataire. Aucun paiement dans l'application.</summary>
public sealed class ServiceRequest : IRaisesDomainEvents
{
    private readonly DomainEventList _domainEvents = new();

    private ServiceRequest()
    {
    }

    public Guid Id { get; private set; }
    public Guid OfferingId { get; private set; }
    public Guid ProviderId { get; private set; }
    public Guid ProviderUserId { get; private set; }
    public Guid ClientId { get; private set; }
    public string Message { get; private set; } = string.Empty;
    public DateOnly? PreferredDate { get; private set; }

    /// <summary>Lieu au niveau de la ville seulement.</summary>
    public string? City { get; private set; }

    public RequestStatus Status { get; private set; }
    public Guid? ConversationId { get; private set; }
    public string? DeclineReason { get; private set; }
    public DateTimeOffset CreatedAt { get; private set; }
    public DateTimeOffset? ViewedAt { get; private set; }
    public DateTimeOffset? RespondedAt { get; private set; }
    public DateTimeOffset? CompletedAt { get; private set; }
    public Guid? CompletedBy { get; private set; }
    public DateTimeOffset? CancelledAt { get; private set; }
    public DateTimeOffset? ReviewReminderSentAt { get; private set; }

    public static ServiceRequest Create(ServiceOffering offering, ProviderProfile provider, Guid clientId, string message, DateOnly? preferredDate,
        string? city, DateTimeOffset now)
    {
        if (provider.UserId == clientId)
        {
            throw new DomainException("Vous ne pouvez pas demander vos propres services.");
        }

        if (!provider.IsSearchable || !offering.IsListed || offering.ProviderId != provider.Id)
        {
            throw new DomainException("Cette offre n'est plus disponible.");
        }

        var text = (message ?? string.Empty).Trim();
        if (text.Length is < 10 or > 2000)
        {
            throw new DomainException("Votre message : 10 à 2 000 caractères.");
        }

        if (preferredDate is { } date && date < DateOnly.FromDateTime(now.UtcDateTime))
        {
            throw new DomainException("La date souhaitée est passée.");
        }

        var request = new ServiceRequest
        {
            Id = Guid.CreateVersion7(now),
            OfferingId = offering.Id,
            ProviderId = provider.Id,
            ProviderUserId = provider.UserId,
            ClientId = clientId,
            Message = text,
            PreferredDate = preferredDate,
            City = ServiceRules.CleanOrNull(city, 80),
            Status = RequestStatus.Sent,
            CreatedAt = now
        };
        request._domainEvents.Raise(new ServiceRequested(request, offering.Title));
        return request;
    }

    public void AttachConversation(Guid conversationId) => ConversationId = conversationId;

    public bool IsParticipant(Guid userId) => userId == ClientId || userId == ProviderUserId;

    /// <summary>Ouverte par le prestataire.</summary>
    public void MarkViewed(DateTimeOffset now)
    {
        if (Status == RequestStatus.Sent)
        {
            (Status, ViewedAt) = (RequestStatus.Viewed, now);
        }
    }

    public void Accept(Guid userId, DateTimeOffset now)
    {
        RequireProvider(userId);
        Require(RequestStatus.Sent, RequestStatus.Viewed);
        (Status, RespondedAt) = (RequestStatus.Accepted, now);
        ViewedAt ??= now;
        _domainEvents.Raise(new ServiceRequestAccepted(this));
    }

    public void Decline(Guid userId, string? reason, DateTimeOffset now)
    {
        RequireProvider(userId);
        Require(RequestStatus.Sent, RequestStatus.Viewed);
        (Status, RespondedAt, DeclineReason) = (RequestStatus.Declined, now, ServiceRules.CleanOrNull(reason, 500));
        ViewedAt ??= now;
        _domainEvents.Raise(new ServiceRequestDeclined(this));
    }

    /// <summary>Prestation réalisée, déclarée par le client ou le prestataire : débloque l'avis.</summary>
    public void Complete(Guid userId, DateTimeOffset now)
    {
        if (!IsParticipant(userId))
        {
            throw new ActionNotAllowedException("Cette demande ne vous concerne pas.");
        }

        Require(RequestStatus.Accepted);
        (Status, CompletedAt, CompletedBy) = (RequestStatus.Completed, now, userId);
        _domainEvents.Raise(new ServiceRequestCompleted(this));
    }

    /// <summary>Annulation par le client avant la réalisation.</summary>
    public void Cancel(Guid userId, DateTimeOffset now)
    {
        if (userId != ClientId)
        {
            throw new ActionNotAllowedException("Seul le client peut annuler sa demande.");
        }

        Require(RequestStatus.Sent, RequestStatus.Viewed, RequestStatus.Accepted);
        (Status, CancelledAt) = (RequestStatus.Cancelled, now);
        _domainEvents.Raise(new ServiceRequestCancelled(this));
    }

    /// <summary>Rappel d'avis envoyé au client.</summary>
    public void MarkReminded(DateTimeOffset now)
    {
        ReviewReminderSentAt = now;
        _domainEvents.Raise(new ReviewReminderDue(this));
    }

    public bool HasDomainEvents() => _domainEvents.Any();

    public IReadOnlyList<IDomainEvent> PullDomainEvents() => _domainEvents.Pull();

    private void RequireProvider(Guid userId)
    {
        if (userId != ProviderUserId)
        {
            throw new ActionNotAllowedException("Seul le prestataire peut répondre à cette demande.");
        }
    }

    private void Require(params RequestStatus[] allowed)
    {
        if (!allowed.Contains(Status))
        {
            throw new DomainException(Status switch
            {
                RequestStatus.Declined => "Cette demande a été refusée.",
                RequestStatus.Cancelled => "Cette demande a été annulée.",
                RequestStatus.Completed => "Cette prestation est déjà terminée.",
                RequestStatus.Accepted => "Cette demande a déjà été acceptée.",
                _ => "Le prestataire n'a pas encore accepté cette demande."
            });
        }
    }
}
