using BeninConnect.Modules.Media.Application;
using BeninConnect.Modules.Media.Domain;

namespace BeninConnect.Modules.Media.Infrastructure;

/// <summary>Formats reconnus sur le contenu (signatures des 12 premiers octets) et retrait des métadonnées.</summary>
public sealed class MediaFormats : IMediaFormats
{
    /// <summary>Extension d'après la signature (12 premiers octets), jamais d'après le nom ou l'en-tête HTTP.</summary>
    public string? DetectImage(ReadOnlySpan<byte> h)
    {
        if (h.Length < 12)
        {
            return null;
        }

        if (h[0] == 0xFF && h[1] == 0xD8 && h[2] == 0xFF)
        {
            return "jpg";
        }

        if (h[..8].SequenceEqual(new byte[] { 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A }))
        {
            return "png";
        }

        if (h[..4].SequenceEqual("RIFF"u8) && h[8..12].SequenceEqual("WEBP"u8))
        {
            return "webp";
        }

        var brand = h[8..12];
        var isHeic = h[4..8].SequenceEqual("ftyp"u8)
                     && (brand.SequenceEqual("heic"u8) || brand.SequenceEqual("heix"u8) || brand.SequenceEqual("mif1"u8));
        return isHeic ? "heic" : null;
    }

    /// <summary>Extension d'après la signature ftyp (12 premiers octets).</summary>
    public string? DetectVideo(ReadOnlySpan<byte> h)
    {
        if (h.Length < 12 || !h[4..8].SequenceEqual("ftyp"u8))
        {
            return null;
        }

        var brand = h[8..12];
        if (brand.SequenceEqual("qt  "u8))
        {
            return "mov";
        }

        ReadOnlySpan<string> mp4 = ["isom", "iso2", "iso4", "iso5", "iso6", "mp41", "mp42", "avc1", "M4V ", "3gp4", "3gp5", "3gp6", "MSNV", "dash"];
        foreach (var b in mp4)
        {
            if (brand.SequenceEqual(System.Text.Encoding.ASCII.GetBytes(b)))
            {
                return "mp4";
            }
        }

        return null;
    }

    /// <summary>Type et extension d'après la signature (12 premiers octets), jamais d'après le nom.</summary>
    public (AttachmentType Type, string Extension)? DetectAttachment(ReadOnlySpan<byte> h)
    {
        if (h.Length < 12)
        {
            return null;
        }

        if (DetectImage(h) is { } image)
        {
            return (AttachmentType.Image, image);
        }

        if (h[..5].SequenceEqual("%PDF-"u8))
        {
            return (AttachmentType.File, "pdf");
        }

        // Enregistrements iOS / Android (AAC dans un conteneur MP4)
        if (h[4..8].SequenceEqual("ftyp"u8))
        {
            var brand = h[8..12];
            if (brand.SequenceEqual("M4A "u8) || brand.SequenceEqual("isom"u8) || brand.SequenceEqual("mp42"u8)
                || brand.SequenceEqual("3gp4"u8) || brand.SequenceEqual("3gp5"u8))
            {
                return (AttachmentType.Audio, "m4a");
            }

            return null;
        }

        if (h[..3].SequenceEqual("ID3"u8) || (h[0] == 0xFF && (h[1] & 0xE6) == 0xE2))
        {
            return (AttachmentType.Audio, "mp3");
        }

        if (h[0] == 0xFF && (h[1] & 0xF6) == 0xF0)
        {
            return (AttachmentType.Audio, "aac");
        }

        if (h[..4].SequenceEqual("RIFF"u8) && h[8..12].SequenceEqual("WAVE"u8))
        {
            return (AttachmentType.Audio, "wav");
        }

        if (h[..4].SequenceEqual("OggS"u8))
        {
            return (AttachmentType.Audio, "ogg");
        }

        return h[..4].SequenceEqual("caff"u8) ? (AttachmentType.Audio, "caf") : null;
    }

    public byte[]? StripMetadata(byte[] data, string extension) => ImageMetadataStripper.Strip(data, extension);
}
