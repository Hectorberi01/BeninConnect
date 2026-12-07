using BeninConnect.Modules.Media.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Media.Application.Commands;
using BeninConnect.Modules.Media.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Media.Application.Media;

public sealed class StoreVideoHandler(IMediaStorage storage, IMediaFormats formats) : IRequestHandler<StoreVideoCommand, MediaResponse>
{
    public async Task<MediaResponse> Handle(StoreVideoCommand request, CancellationToken ct)
    {
        if (request.Length == 0)
        {
            throw new DomainException("Aucune vidéo reçue.");
        }

        if (request.Length > VideoFile.MaxBytes)
        {
            throw new DomainException("La vidéo ne doit pas dépasser 60 Mo.");
        }

        var header = new byte[12];
        await request.Content.ReadAtLeastAsync(header, header.Length, throwOnEndOfStream: false, ct);
        request.Content.Position = 0;

        var extension = formats.DetectVideo(header) ?? throw new DomainException("Format non pris en charge : envoyez une vidéo MP4 ou MOV.");
        var name = ImageFile.NewName(extension);
        await storage.SaveAsync(name, request.Content, ImageFile.ContentType(name), ct);
        return new MediaResponse(ImageFile.PathPrefix + name);
    }
}
