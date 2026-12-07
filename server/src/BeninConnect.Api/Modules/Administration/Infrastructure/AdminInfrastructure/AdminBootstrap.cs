using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Modules.Administration.Infrastructure.Persistence;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.IdentityModel.JsonWebTokens;
using BeninConnect.Modules.Administration.Domain.AdminUsers;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Administration.Infrastructure.AdminInfrastructure;

/// <summary>Premier SuperAdmin hors démonstration : créé depuis la configuration si aucun compte n'existe.</summary>
public static class AdminBootstrap
{
    public static async Task EnsureAsync(IServiceProvider services, IConfiguration config, CancellationToken ct = default)
    {
        var email = config["Admin:BootstrapEmail"];
        var password = config["Admin:BootstrapPassword"];
        if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(password))
        {
            return;
        }

        var db = services.GetRequiredService<AdministrationDbContext>();
        if (await db.AdminUsers.AnyAsync(ct))
        {
            return;
        }

        var hasher = services.GetRequiredService<IPasswordHasher>();
        db.AdminUsers.Add(AdminUser.Create(Guid.NewGuid(), email, "Super administrateur", hasher.Hash(password), AdminRole.SuperAdmin,
            services.GetRequiredService<TimeProvider>().GetUtcNow()));
        await db.SaveChangesAsync(ct);
    }
}
