using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Commands;
using BeninConnect.Modules.Identity.Application.Dtos;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Identity.Application.Auth.Handlers;

public sealed class LoginHandler(IIdentityDb db, IPasswordHasher hasher, IMemberTokenService tokens) : IRequestHandler<LoginCommand, AuthResponse>
{
    public async Task<AuthResponse> Handle(LoginCommand request, CancellationToken ct)
    {
        var email = User.NormalizeEmail(request.Email);
        var user = await db.Users.FirstOrDefaultAsync(u => u.Email == email, ct);
        // Compte officiel : jamais de connexion (publie seulement via le module éditorial)
        if (user is null || user.IsOfficial || !hasher.Verify(user.PasswordHash, request.Password))
        {
            throw new DomainException("Email ou mot de passe incorrect.");
        }

        if (!user.IsEmailVerified)
        {
            throw new DomainException("Vérifiez d'abord votre adresse email.");
        }

        if (user.IsSuspended)
        {
            throw new ForbiddenException("Votre compte est suspendu. Contactez l'équipe BéninConnect.");
        }

        return new AuthResponse(tokens.CreateToken(user), user.ToDto());
    }
}
