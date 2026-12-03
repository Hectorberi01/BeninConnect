using BeninConnect.Modules.Media.Domain;

namespace BeninConnect.Modules.Media.Application;

/// <summary>Lecture des formats de fichiers (implémentée dans Infrastructure). Le format vient du contenu, jamais du nom.</summary>
public interface IMediaFormats
{
    /// <summary>jpg, png, webp ou heic d'après les 12 premiers octets ; null : non reconnu.</summary>
    string? DetectImage(ReadOnlySpan<byte> header);

    /// <summary>mp4 ou mov ; null : non reconnu.</summary>
    string? DetectVideo(ReadOnlySpan<byte> header);

    /// <summary>Photo, PDF ou audio ; null : non reconnu.</summary>
    (AttachmentType Type, string Extension)? DetectAttachment(ReadOnlySpan<byte> header);

    /// <summary>Copie sans EXIF / XMP (jpg, png, webp) ; null : image illisible.</summary>
    byte[]? StripMetadata(byte[] data, string extension);
}
