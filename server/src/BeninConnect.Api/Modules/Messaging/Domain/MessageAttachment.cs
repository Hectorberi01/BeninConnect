namespace BeninConnect.Modules.Messaging.Domain;

/// <summary>Pièce jointe privée (photo, PDF, message vocal) ; Name : nom du fichier dans le stockage privé.</summary>
public sealed record MessageAttachment(string Name, AttachmentKind Kind, string FileName, string ContentType, long Size, int? DurationMs)
{
    public const int MaxFileNameLength = 120;

    /// <summary>Nom affiché : sans chemin, ni caractère de contrôle, 120 caractères au plus.</summary>
    public static string CleanFileName(string? fileName, string fallback)
    {
        var name = Path.GetFileName((fileName ?? string.Empty).Replace('\\', '/'));
        name = new string(name.Where(ch => !char.IsControl(ch)).ToArray()).Trim();
        if (name.Length == 0)
        {
            return fallback;
        }

        return name.Length <= MaxFileNameLength ? name : name[..MaxFileNameLength];
    }
}
