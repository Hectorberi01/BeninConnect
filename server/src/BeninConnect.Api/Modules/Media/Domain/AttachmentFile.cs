using System.Text.RegularExpressions;

namespace BeninConnect.Modules.Media.Domain;

public enum AttachmentType
{
    Image,
    Audio,
    File
}

/// <summary>Pièce jointe d'une discussion (photo, PDF, message vocal) : format reconnu sur le contenu, 20 Mo au plus.</summary>
public static partial class AttachmentFile
{
    public const long MaxBytes = 20 * 1024 * 1024;

    public static bool IsValidName(string name) => NameRegex().IsMatch(name);

    public static string ContentType(string name) => Path.GetExtension(name).ToLowerInvariant() switch
    {
        ".pdf" => "application/pdf",
        ".m4a" => "audio/mp4",
        ".mp3" => "audio/mpeg",
        ".aac" => "audio/aac",
        ".wav" => "audio/wav",
        ".ogg" => "audio/ogg",
        ".caf" => "audio/x-caf",
        var ext => ImageFile.ContentType("x" + ext),
    };

    [GeneratedRegex("^[a-f0-9]{32}\\.(jpg|png|webp|heic|pdf|m4a|mp3|aac|wav|ogg|caf)$")]
    private static partial Regex NameRegex();
}
