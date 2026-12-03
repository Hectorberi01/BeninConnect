namespace BeninConnect.Shared.Application;

/// <summary>Fait publié par un module (contrat public, dans Modules/X/Contracts).</summary>
public interface IIntegrationEvent;

public interface IIntegrationEventHandler<in TEvent>
    where TEvent : IIntegrationEvent
{
    Task Handle(TEvent integrationEvent, CancellationToken ct);
}

/// <summary>Réaction à un événement de domaine, dans la transaction de l'agrégat (souvent : publier un événement d'intégration).</summary>
public interface IDomainEventHandler<in TEvent>
    where TEvent : Domain.IDomainEvent
{
    Task Handle(TEvent domainEvent, CancellationToken ct);
}

/// <summary>
/// Bus avec outbox. Dans une requête ISender, publier AVANT SaveChangesAsync : l'événement est écrit dans la même
/// transaction que l'agrégat, puis distribué à la fin de la requête. Hors requête : écrit et distribué aussitôt.
/// </summary>
public interface IEventBus
{
    Task PublishAsync<TEvent>(TEvent integrationEvent, CancellationToken ct)
        where TEvent : IIntegrationEvent;
}

/// <summary>Lot d'événements d'un cas d'usage, ouvert et fermé par ISender.</summary>
public interface IEventBatch
{
    /// <summary>false : un lot est déjà ouvert (requête imbriquée) ; c'est lui qui distribuera.</summary>
    bool Open();

    /// <summary>Succès : écrit les événements restants puis les distribue.</summary>
    Task CompleteAsync(CancellationToken ct);

    /// <summary>Échec : les événements non enregistrés sont abandonnés (ceux déjà écrits seront repris par outbox.dispatch).</summary>
    void Abandon();
}
