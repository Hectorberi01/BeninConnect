namespace BeninConnect.Shared.Application;

/// <summary>Opérations communes aux ports de base de données des modules (IXxxDb), sans exposer EF.</summary>
public interface IModuleDb
{
    Task<int> SaveChangesAsync(CancellationToken cancellationToken = default);

    /// <summary>Oublie les modifications non enregistrées (après un enregistrement refusé, par exemple un doublon).</summary>
    void DiscardChanges();

    /// <summary>Ne suit plus les entités chargées (traitements par lots, pour libérer la mémoire).</summary>
    void ClearTracking();
}
