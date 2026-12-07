using BeninConnect.Modules.Media.Contracts.Dtos;

namespace BeninConnect.Modules.Media.Contracts;

public interface IMediaModule
{
    /// <summary>Nombre de photos envoyées et volume total (page Système de la console).</summary>
    Task<MediaUsage> UsageAsync(CancellationToken ct);

    /// <summary>
    /// Enregistre une pièce jointe privée (photo, PDF, audio ; 20 Mo) après contrôle du format.
    /// Le contenu doit permettre la lecture répétée (Seek). Lève une DomainException si le fichier est refusé.
    /// </summary>
    Task<StoredAttachment> SaveAttachmentAsync(Stream content, long length, CancellationToken ct);

    /// <summary>null : fichier absent. L'appelant vérifie au préalable le droit d'accès.</summary>
    Task<AttachmentContent?> OpenAttachmentAsync(string name, CancellationToken ct);

    /// <summary>
    /// Enregistre une photo publique (JPEG, PNG, WebP, HEIC ; 10 Mo) et renvoie son chemin (uploads/…).
    /// Le contenu doit permettre la relecture (Seek). Lève une DomainException si le fichier est refusé.
    /// </summary>
    Task<string> SaveImageAsync(Stream content, long length, CancellationToken ct);

    /// <summary>
    /// Photo publique sans métadonnées (EXIF, localisation) : JPEG, PNG ou WebP, maxBytes au plus. Renvoie le chemin (uploads/…).
    /// </summary>
    Task<string> SaveCleanImageAsync(Stream content, long length, long maxBytes, CancellationToken ct);

    /// <summary>URL absolue d'une photo envoyée (uploads/…) : bucket public, sinon relais de l'API. null : pas une photo envoyée.</summary>
    string? ImageUrl(string? path);
}
