namespace BeninConnect.Modules.Media.Infrastructure.Storage;

/// <summary>Compatible AWS S3, Cloudflare R2, Hetzner Object Storage, Scaleway, OVHcloud, MinIO.</summary>
public sealed class S3Settings
{
    /// <summary>Point d'accès, ex. https://fsn1.your-objectstorage.com ; vide = AWS S3 (Region).</summary>
    public string? ServiceUrl { get; set; }
    public string Region { get; set; } = "auto";
    public string Bucket { get; set; } = string.Empty;
    public string AccessKey { get; set; } = string.Empty;
    public string SecretKey { get; set; } = string.Empty;
    /// <summary>URL publique du bucket ou du CDN (ex. https://media.beninconnect.app). Vide = l'API relaie les photos.</summary>
    public string? PublicBaseUrl { get; set; }
    public bool ForcePathStyle { get; set; } = true;
    /// <summary>Crée le bucket s'il n'existe pas (MinIO auto-hébergé). Inutile chez un fournisseur.</summary>
    public bool CreateBucket { get; set; }

    /// <summary>
    /// Bucket des pièces jointes des discussions (privé, jamais public). Vide : même bucket que les photos, préfixe private/.
    /// À renseigner si le bucket principal est public (PublicBaseUrl, domaine public R2).
    /// </summary>
    public string? PrivateBucket { get; set; }

    public S3Settings WithBucket(string bucket) => new()
    {
        ServiceUrl = ServiceUrl, Region = Region, Bucket = bucket, AccessKey = AccessKey, SecretKey = SecretKey,
        ForcePathStyle = ForcePathStyle, CreateBucket = CreateBucket,
    };
}
