using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Application;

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
