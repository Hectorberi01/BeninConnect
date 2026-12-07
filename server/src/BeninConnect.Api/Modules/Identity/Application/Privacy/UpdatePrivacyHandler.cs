using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Commands;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Privacy;

public sealed class UpdatePrivacyHandler(IIdentityDb db, ICurrentUser me) : IRequestHandler<UpdatePrivacyCommand, PrivacySettingsDto>
{
    public async Task<PrivacySettingsDto> Handle(UpdatePrivacyCommand request, CancellationToken ct)
    {
        var user = await db.Users.FindAsync([me.Id], ct) ?? throw new NotFoundException("Compte");
        user.UpdatePrivacy(request.PrivateProfile, request.ShowCity, request.AllowMessages);
        await db.SaveChangesAsync(ct);
        return user.Privacy();
    }
}
