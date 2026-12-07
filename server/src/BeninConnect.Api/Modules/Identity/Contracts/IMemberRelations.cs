namespace BeninConnect.Modules.Identity.Contracts;

/// <summary>Relations entre membres : blocages, messages acceptés.</summary>
public interface IMemberRelations
{
    /// <summary>Membres que userId a bloqués ou qui l'ont bloqué : contenus et messages masqués dans les deux sens.</summary>
    Task<IReadOnlySet<Guid>> GetBlockedRelationsAsync(Guid userId, CancellationToken ct);

    /// <summary>Réglage « Autoriser les messages » : false, aucune nouvelle discussion.</summary>
    Task<bool> AcceptsNewMessagesAsync(Guid userId, CancellationToken ct);
}
