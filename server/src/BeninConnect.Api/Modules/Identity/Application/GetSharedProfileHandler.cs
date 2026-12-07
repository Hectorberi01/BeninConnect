using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Application.Dtos;
using BeninConnect.Modules.Identity.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application;

public sealed class GetSharedProfileHandler(IMemberDirectory memberDirectory, IMediaModule media) : IRequestHandler<GetSharedProfileQuery, SharedProfileDto?>
{
    public async Task<SharedProfileDto?> Handle(GetSharedProfileQuery request, CancellationToken ct) =>
        (await memberDirectory.GetUsersForViewerAsync(null, [request.Id], ct)).GetValueOrDefault(request.Id) is { } user
            ? new SharedProfileDto(request.Id, user.FirstName, user.LastName, user.City, user.Country, user.AvatarColor, media.ImageUrl(user.AvatarImage))
            : null;
}
