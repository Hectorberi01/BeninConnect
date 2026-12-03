using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Application;

/// <summary>Profil affiché sur la page publique (règles de confidentialité d'un visiteur anonyme). AvatarUrl absolue.</summary>
public sealed record SharedProfileDto(Guid Id, string FirstName, string LastName, string City, string Country, string AvatarColor, string? AvatarUrl);

/// <summary>null : membre introuvable ou supprimé.</summary>
public sealed record GetSharedProfileQuery(Guid Id) : IQuery<SharedProfileDto?>;

public sealed class GetSharedProfileHandler(IMemberDirectory memberDirectory, IMediaModule media) : IRequestHandler<GetSharedProfileQuery, SharedProfileDto?>
{
    public async Task<SharedProfileDto?> Handle(GetSharedProfileQuery request, CancellationToken ct) =>
        (await memberDirectory.GetUsersForViewerAsync(null, [request.Id], ct)).GetValueOrDefault(request.Id) is { } user
            ? new SharedProfileDto(request.Id, user.FirstName, user.LastName, user.City, user.Country, user.AvatarColor, media.ImageUrl(user.AvatarImage))
            : null;
}
