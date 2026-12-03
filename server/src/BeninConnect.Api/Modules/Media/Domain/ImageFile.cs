using System.Text.RegularExpressions;

namespace BeninConnect.Modules.Media.Domain;

/// <summary>Photo envoyée par un membre : nom unique (jamais modifié), format reconnu sur le contenu.</summary>
public static partial class ImageFile
{
    public const long MaxBytes = 10 * 1024 * 1024;

    /// <summary>Chemin public stocké par les autres modules : « uploads/{nom} ».</summary>
    public const string PathPrefix = "uploads/";

    public static string NewName(string extension) => $"{Guid.NewGuid():N}.{extension}";

    public static bool IsValidName(string name) => NameRegex().IsMatch(name);

    public static string ContentType(string name) => Path.GetExtension(name).ToLowerInvariant() switch
    {
        ".jpg" => "image/jpeg",
        ".png" => "image/png",
        ".webp" => "image/webp",
        ".heic" => "image/heic",
        ".mp4" => "video/mp4",
        ".mov" => "video/quicktime",
        _ => "application/octet-stream",
    };

    /// <summary>Photos et vidéos des publications (même dossier public uploads/).</summary>
    [GeneratedRegex("^[a-f0-9]{32}\\.(jpg|png|webp|heic|mp4|mov)$")]
    private static partial Regex NameRegex();
}
