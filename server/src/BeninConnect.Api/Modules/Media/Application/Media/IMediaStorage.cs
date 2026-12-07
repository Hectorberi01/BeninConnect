using BeninConnect.Modules.Media.Application.Dtos;

namespace BeninConnect.Modules.Media.Application.Media;

/// <summary>Disque local ou stockage objet S3.</summary>
public interface IMediaStorage
{
    Task SaveAsync(string name, Stream content, string contentType, CancellationToken ct);

    /// <summary>null : photo absente.</summary>
    Task<StoredImage?> OpenAsync(string name, CancellationToken ct);

    Task<(long Files, long Bytes)> UsageAsync(CancellationToken ct);

    /// <summary>Sans effet si la photo n'existe pas.</summary>
    Task DeleteAsync(string name, CancellationToken ct);

    /// <summary>Octets From..To (To null : jusqu'à la fin) ; null si le fichier est absent ou la plage invalide.</summary>
    Task<StoredRange?> OpenRangeAsync(string name, long from, long? to, CancellationToken ct);

    /// <summary>Tous les fichiers stockés (nettoyage des fichiers orphelins).</summary>
    IAsyncEnumerable<StoredFile> ListAsync(CancellationToken ct);
}
