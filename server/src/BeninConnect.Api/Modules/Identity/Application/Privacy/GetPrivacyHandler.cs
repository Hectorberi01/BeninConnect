using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Identity.Application;

public sealed class GetPrivacyHandler(IIdentityDb db, ICurrentUser me) : IRequestHandler<GetPrivacyQuery, PrivacySettingsDto>
{
    public async Task<PrivacySettingsDto> Handle(GetPrivacyQuery request, CancellationToken ct)
    {
        var userPrivacy = await db.Users.AsNoTracking().FirstOrDefaultAsync(u => u.Id == me.Id, ct);
        if (userPrivacy == null)
        {
            throw new Exception($"User with id {me.Id} not found");
        }

        return userPrivacy.Privacy();
    }
}
