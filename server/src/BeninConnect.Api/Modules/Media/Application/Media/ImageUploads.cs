using BeninConnect.Modules.Media.Domain;
using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Media.Application.Media;

/// <summary>Photos publiques (uploads/…) : taille et format contrôlés avant l'enregistrement.</summary>
public sealed class ImageUploads(IMediaStorage storage, IMediaFormats formats)
{
    /// <summary>Le contenu doit permettre la relecture (Seek).</summary>
    public async Task<string> SaveAsync(Stream content, long length, CancellationToken ct)
    {
        if (length == 0)
        {
            throw new DomainException("Aucune image reçue.");
        }

        if (length > ImageFile.MaxBytes)
        {
            throw new DomainException("L'image ne doit pas dépasser 10 Mo.");
        }

        var header = new byte[12];
        await content.ReadAtLeastAsync(header, header.Length, throwOnEndOfStream: false, ct);
        content.Position = 0;

        var extension = formats.DetectImage(header)
                        ?? throw new DomainException("Format non pris en charge : utilisez une photo JPEG, PNG, WebP ou HEIC.");
        var name = ImageFile.NewName(extension);
        await storage.SaveAsync(name, content, ImageFile.ContentType(name), ct);
        return ImageFile.PathPrefix + name;
    }

    /// <summary>Photo sans métadonnées : contrôle du format réel, retrait EXIF / XMP, puis enregistrement.</summary>
    public async Task<string> SaveCleanAsync(Stream content, long length, long maxBytes, CancellationToken ct)
    {
        if (length == 0)
        {
            throw new DomainException("Aucune image reçue.");
        }

        if (length > maxBytes)
        {
            throw new DomainException($"L'image ne doit pas dépasser {maxBytes / (1024 * 1024)} Mo.");
        }

        using var buffer = new MemoryStream((int)length);
        await content.CopyToAsync(buffer, ct);
        var data = buffer.ToArray();
        var extension = formats.DetectImage(data.AsSpan(0, Math.Min(12, data.Length)));
        if (extension is not ("jpg" or "png" or "webp"))
        {
            throw new DomainException("Format non pris en charge : utilisez une photo JPEG, PNG ou WebP.");
        }

        var clean = formats.StripMetadata(data, extension) ?? throw new DomainException("Image illisible ou endommagée.");
        var name = ImageFile.NewName(extension);
        await storage.SaveAsync(name, new MemoryStream(clean), ImageFile.ContentType(name), ct);
        return ImageFile.PathPrefix + name;
    }
}
