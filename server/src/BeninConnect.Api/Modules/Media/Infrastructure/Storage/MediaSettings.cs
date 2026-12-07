namespace BeninConnect.Modules.Media.Infrastructure.Storage;

/// <summary>Section « Media » : disque local (développement, VPS simple) ou stockage objet S3.</summary>
public sealed class MediaSettings
{
    public const string Section = "Media";

    /// <summary>local | s3</summary>
    public string Provider { get; set; } = "local";

    /// <summary>Dossier racine en mode local (photos dans Root/uploads).</summary>
    public string? Root { get; set; }
    public S3Settings S3 { get; set; } = new();
    public bool IsS3 => Provider.Equals("s3", StringComparison.OrdinalIgnoreCase);

    /// <summary>Mode local : photos publiques (servies sous /uploads).</summary>
    public string UploadsDirectory(string contentRoot) => Path.Combine(RootDirectory(contentRoot), "uploads");

    /// <summary>Mode local : pièces jointes, jamais servies directement.</summary>
    public string PrivateDirectory(string contentRoot) => Path.Combine(RootDirectory(contentRoot), "private");

    private string RootDirectory(string contentRoot) => Root is { Length: > 0 } configured ? configured : Path.Combine(contentRoot, "media");
}
