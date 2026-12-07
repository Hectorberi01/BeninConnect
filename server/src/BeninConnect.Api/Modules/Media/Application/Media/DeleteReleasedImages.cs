using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Media.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Media.Contracts.Events;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Media.Application.Media;

/// <summary>Efface les photos envoyées par les membres (uploads/...) ; les images du jeu de démonstration sont ignorées.</summary>
public sealed class DeleteReleasedImages(IMediaStorage storage) : IIntegrationEventHandler<ImagesReleased>
{
    public async Task Handle(ImagesReleased e, CancellationToken ct)
    {
        foreach (var path in e.Paths.Distinct())
        {
            if (!path.StartsWith(ImageFile.PathPrefix, StringComparison.Ordinal))
            {
                continue;
            }

            var name = path[ImageFile.PathPrefix.Length..];
            if (ImageFile.IsValidName(name))
            {
                await storage.DeleteAsync(name, ct);
            }
        }
    }
}
