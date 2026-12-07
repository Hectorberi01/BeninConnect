using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Commands;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Users;

public sealed class UpdateProfileHandler(IIdentityDb db, ICurrentUser me) : IRequestHandler<UpdateProfileCommand, UserDto>
{
    public async Task<UserDto> Handle(UpdateProfileCommand request, CancellationToken ct)
    {
        var user = await db.Users.FindAsync([me.Id], ct) ?? throw new NotFoundException("Compte");
        user.UpdateProfile(request.FirstName, request.LastName, request.Profession ?? "", request.Country, request.City, request.Bio ?? "", request.Interests ?? []);
        user.UpdateImages(request.AvatarImage, request.CoverImage);
        await db.SaveChangesAsync(ct);
        return user.ToDto();
    }
}
