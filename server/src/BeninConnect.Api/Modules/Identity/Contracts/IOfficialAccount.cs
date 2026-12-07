namespace BeninConnect.Modules.Identity.Contracts;

/// <summary>Compte officiel BéninConnect (publications éditoriales, support).</summary>
public interface IOfficialAccount
{
    /// <summary>Compte officiel existant (le plus ancien), sinon créé avec les valeurs par défaut. Sert aussi au support.</summary>
    Task<Guid> GetOfficialAccountAsync(CancellationToken ct);

    /// <summary>Compte officiel (publications éditoriales) : créé s'il n'existe pas, renvoie son identifiant.</summary>
    Task<Guid> EnsureOfficialAccountAsync(string name, string email, string bio, CancellationToken ct);
}
