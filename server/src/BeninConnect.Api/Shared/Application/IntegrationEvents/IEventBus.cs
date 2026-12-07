namespace BeninConnect.Shared.Application.IntegrationEvents;

/// <summary>
/// Bus avec outbox. Dans une requête ISender, publier AVANT SaveChangesAsync : l'événement est écrit dans la même
/// transaction que l'agrégat, puis distribué à la fin de la requête. Hors requête : écrit et distribué aussitôt.
/// </summary>
public interface IEventBus
{
    Task PublishAsync<TEvent>(TEvent integrationEvent, CancellationToken ct)
        where TEvent : IIntegrationEvent;

    /// <summary>
    /// Compensation d'une requête qui échoue (fichier enregistré mais message refusé…) : écrit et distribué aussitôt,
    /// hors du lot de la requête, qui sera abandonné.
    /// </summary>
    Task PublishNowAsync<TEvent>(TEvent integrationEvent, CancellationToken ct)
        where TEvent : IIntegrationEvent;
}
