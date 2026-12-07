using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Administration.Application.Commands;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Administration.Application.AdminBanners.Handlers;

public sealed class UploadBannerImageHandler(IAdminSession admin, IMediaModule media, IImageSizeReader sizes) : IRequestHandler<UploadBannerImageCommand, BannerImageDto>
{
    public async Task<BannerImageDto> Handle(UploadBannerImageCommand c, CancellationToken ct)
    {
        await admin.GetAsync(ct);
        if (c.Length is <= 0 or > 10 * 1024 * 1024)
        {
            throw new DomainException(c.Length <= 0 ? "Aucune image reçue." : "L'image ne doit pas dépasser 10 Mo.");
        }

        // Dimensions contrôlées avant l'enregistrement (format 16:9 attendu)
        using var buffer = new MemoryStream();
        await c.Content.CopyToAsync(buffer, ct);
        var size = sizes.Read(buffer.GetBuffer().AsSpan(0, (int)buffer.Length))
                   ?? throw new DomainException("Format non pris en charge pour une bannière : utilisez une image JPEG, PNG ou WebP.");
        BannerRules.ValidateImageSize(size.Width, size.Height);
        buffer.Position = 0;
        return new BannerImageDto(await media.SaveImageAsync(buffer, buffer.Length, ct), size.Width, size.Height);
    }
}
