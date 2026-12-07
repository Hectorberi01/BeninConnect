using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Queries;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Privacy;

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
