namespace BeninConnect.Shared.Application;

/// <summary>Photos publiques (uploads/…) encore utilisées par un module : jamais effacées par le nettoyage des fichiers orphelins.</summary>
public interface IMediaReferences
{
    Task<IReadOnlyCollection<string>> ImagePathsAsync(CancellationToken ct);
}
