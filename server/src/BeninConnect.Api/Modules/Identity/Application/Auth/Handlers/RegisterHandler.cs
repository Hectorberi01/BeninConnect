using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Commands;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Identity.Application.Auth.Handlers;

public sealed class RegisterHandler(IIdentityDb db, IPasswordHasher hasher, AuthSettings settings, IEmailSender mailer, TimeProvider clock)
    : IRequestHandler<RegisterCommand, UserDto>
{
    public async Task<UserDto> Handle(RegisterCommand request, CancellationToken ct)
    {
        var email = User.NormalizeEmail(request.Email);
        if (await db.Users.AnyAsync(u => u.Email == email, ct))
        {
            throw new ConflictException("Un compte existe déjà avec cette adresse email.");
        }

        var code = AuthEmails.NewCode(settings);
        var user = User.Register(
            Guid.NewGuid(), request.FirstName, request.LastName, email, hasher.Hash(request.Password),
            request.Country, request.City, clock.GetUtcNow(),
            IdentityCatalog.AvatarColors[Math.Abs(email.GetHashCode()) % IdentityCatalog.AvatarColors.Length], code);

        db.Users.Add(user);
        await db.SaveChangesAsync(ct);
        await AuthEmails.SendVerificationAsync(mailer, user, code, ct);
        return user.ToDto();
    }
}
