namespace BeninConnect.Shared.Application.IntegrationEvents;

/// <summary>Lot d'événements d'un cas d'usage, ouvert et fermé par ISender.</summary>
public interface IEventBatch
{
    /// <summary>false : un lot est déjà ouvert (requête imbriquée) ; c'est lui qui distribuera.</summary>
    bool Open();

    /// <summary>Succès : écrit les événements restants puis les distribue.</summary>
    Task CompleteAsync(CancellationToken ct);

    /// <summary>Échec : les événements non enregistrés sont abandonnés ; ceux déjà validés en base sont distribués quand même.</summary>
    Task AbandonAsync(CancellationToken ct);
}
