using BeninConnect.Host.DemoData;
using BeninConnect.Modules.Administration.Infrastructure;
using BeninConnect.Modules.Identity.Infrastructure.Persistence;
using BeninConnect.Shared.Infrastructure;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Infrastructure.AdminInfrastructure;
using BeninConnect.Shared.Infrastructure.Dtos;

namespace BeninConnect.Host;

/// <summary>Migrations de chaque module (un schéma PostgreSQL chacun), jeu de démonstration, premier SuperAdmin.</summary>
public static class DatabaseStartup
{
    public static async Task InitializeAsync(IServiceProvider root, IConfiguration config, CancellationToken ct = default)
    {
        using var scope = root.CreateScope();
        var services = scope.ServiceProvider;
        await MigrateAllAsync(services, ct);

        if (config.GetValue("Database:SeedDemoData", true) && !await services.GetRequiredService<IdentityDbContext>().Users.AnyAsync(ct))
        {
            await services.GetRequiredService<DemoDataSeeder>().SeedAsync(ct);
        }

        await AdminBootstrap.EnsureAsync(services, config, ct);
    }

    public static async Task MigrateAllAsync(IServiceProvider services, CancellationToken ct)
    {
        foreach (var module in services.GetServices<ModuleDatabase>())
        {
            var db = (DbContext)services.GetRequiredService(module.ContextType);
            if (!db.Database.GetMigrations().Any())
            {
                throw new InvalidOperationException($"Aucune migration EF pour le module {module.Module} : lancez tools/ef-migrations.sh.");
            }

            await db.Database.MigrateAsync(ct);
        }
    }
}
