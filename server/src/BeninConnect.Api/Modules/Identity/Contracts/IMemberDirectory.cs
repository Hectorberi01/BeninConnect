using BeninConnect.Modules.Identity.Contracts.Dtos;

namespace BeninConnect.Modules.Identity.Contracts;

// Contrat public du module Identity : seule partie visible des autres modules.

/// <summary>Annuaire des membres : existence, profils, noms.</summary>
public interface IMemberDirectory
{
    Task<bool> ExistsAsync(Guid userId, CancellationToken ct);

    Task<IReadOnlyDictionary<Guid, UserDto>> GetUsersAsync(IEnumerable<Guid> ids, CancellationToken ct);

    /// <summary>Prénom + nom ; les membres absents ne figurent pas dans le résultat.</summary>
    Task<IReadOnlyDictionary<Guid, string>> GetNamesAsync(IEnumerable<Guid> ids, CancellationToken ct);

    /// <summary>Membres vus par « viewerId » (null : visiteur anonyme) : email masqué, confidentialité appliquée.</summary>
    Task<IReadOnlyDictionary<Guid, UserDto>> GetUsersForViewerAsync(Guid? viewerId, IEnumerable<Guid> ids, CancellationToken ct);

    /// <summary>Membres actifs (email vérifié, non suspendus, hors compte officiel), par identifiant croissant après « after ».</summary>
    Task<IReadOnlyList<Guid>> GetActiveMemberIdsAsync(Guid? after, int take, CancellationToken ct);
}
