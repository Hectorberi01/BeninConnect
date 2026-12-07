namespace BeninConnect.Shared.Application.IntegrationEvents;

/// <summary>Réaction à un événement de domaine, dans la transaction de l'agrégat (souvent : publier un événement d'intégration).</summary>
public interface IDomainEventHandler<in TEvent>
    where TEvent : BeninConnect.Shared.Domain.DomainEvents.IDomainEvent
{
    Task Handle(TEvent domainEvent, CancellationToken ct);
}
