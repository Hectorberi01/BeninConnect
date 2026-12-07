using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Media.Contracts.Events;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Application.ProviderSelf.Handlers;

/// <summary>Justificatif privé : visible seulement par l'équipe de modération.</summary>
public sealed class UploadDocumentHandler(IServicesDb db, IMediaModule media, IEventBus bus, TimeProvider clock, MyProviderStore providerStore) : IRequestHandler<UploadDocumentCommand, DocumentDto>
{
    public async Task<DocumentDto> Handle(UploadDocumentCommand request, CancellationToken ct)
    {
        var profile = await providerStore.MineAsync(ct);
        if (await db.Documents.CountAsync(d => d.ProviderId == profile.Id && d.Status == DocumentStatus.Pending, ct) >= 5)
        {
            throw new DomainException("5 justificatifs au plus en attente de vérification.");
        }

        var stored = await media.SaveAttachmentAsync(request.Content, request.Length, ct);
        if (stored.Kind == "Audio")
        {
            // Refusé : le fichier déjà enregistré est effacé, hors du lot de la requête (abandonné)
            await bus.PublishNowAsync(new AttachmentsReleased([stored.Name]), CancellationToken.None);
            throw new DomainException("Justificatif : photo ou PDF uniquement.");
        }

        var document = ProviderDocument.Create(profile.Id, request.Kind, stored.Name, request.FileName ?? string.Empty, stored.ContentType, stored.Size,
            clock.GetUtcNow());
        db.Documents.Add(document);
        await db.SaveChangesAsync(ct);
        return document.ToDto();
    }
}
