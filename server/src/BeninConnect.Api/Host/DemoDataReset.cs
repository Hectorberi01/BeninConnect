using BeninConnect.Host.DemoData;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Infrastructure;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Infrastructure.Dtos;

namespace BeninConnect.Host;

/// <summary>Développement : base effacée, migrée puis remplie avec le jeu de démonstration.</summary>
public sealed class DemoDataReset(IServiceProvider services, IEnumerable<ModuleDatabase> databases, DemoDataSeeder seeder) : IDemoDataReset
{
    public async Task ResetAsync(CancellationToken ct)
    {
        var first = (DbContext)services.GetRequiredService(databases.First().ContextType);
        await first.Database.EnsureDeletedAsync(ct);
        await DatabaseStartup.MigrateAllAsync(services, ct);
        await seeder.SeedAsync(ct);
    }
}
