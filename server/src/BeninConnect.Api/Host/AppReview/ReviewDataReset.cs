using BeninConnect.Host.DemoData;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Infrastructure;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Infrastructure.Dtos;

namespace BeninConnect.Host.AppReview;

/// <summary>Mode Review : vide toutes les tables des modules (schéma et migrations gardés), puis recharge la démo.</summary>
public sealed class ReviewDataReset(IServiceProvider services, IEnumerable<ModuleDatabase> databases, DemoDataSeeder seeder) : IDemoDataReset
{
    public async Task ResetAsync(CancellationToken ct)
    {
        var contexts = databases.Select(d => (DbContext)services.GetRequiredService(d.ContextType)).ToList();
        var tables = contexts
            .SelectMany(db => db.Model.GetEntityTypes())
            .Where(e => e.GetTableName() is not null && e.GetViewName() is null)
            .Select(e => $"\"{e.GetSchema() ?? "public"}\".\"{e.GetTableName()}\"")
            .Distinct()
            .ToList();

        // Une seule instruction : les clés étrangères entre tables ne gênent pas
        await contexts[0].Database.ExecuteSqlRawAsync($"TRUNCATE TABLE {string.Join(", ", tables)} RESTART IDENTITY CASCADE", ct);
        foreach (var db in contexts)
        {
            db.ChangeTracker.Clear();
        }

        await seeder.SeedAsync(ct);
    }
}
