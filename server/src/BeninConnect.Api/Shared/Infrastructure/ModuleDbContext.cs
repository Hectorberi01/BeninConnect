using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Shared.Infrastructure;

/// <summary>DbContext d'un module : schéma PostgreSQL dédié, aucune clé étrangère vers un autre module.</summary>
public abstract class ModuleDbContext(DbContextOptions options, string schema) : DbContext(options), IModuleDb
{
    public string Schema { get; } = schema;

    public void DiscardChanges()
    {
        foreach (var entry in ChangeTracker.Entries().ToList())
        {
            switch (entry.State)
            {
                case EntityState.Added:
                    entry.State = EntityState.Detached;
                    break;
                case EntityState.Modified or EntityState.Deleted:
                    entry.CurrentValues.SetValues(entry.OriginalValues);
                    entry.State = EntityState.Unchanged;
                    break;
            }
        }
    }

    public void ClearTracking() => ChangeTracker.Clear();

    public Task InTransactionAsync(Func<Task> work, CancellationToken ct) =>
        Database.CreateExecutionStrategy().ExecuteAsync(async () =>
        {
            await using var transaction = await Database.BeginTransactionAsync(ct);
            await work();
            await transaction.CommitAsync(ct);
        });

    protected override void ConfigureConventions(ModelConfigurationBuilder builder)
    {
        // Enums en texte : lisibles en base et stables si l'ordre change.
        builder.Properties<Enum>().HaveConversion<string>().HaveMaxLength(32);
    }

    protected override void OnModelCreating(ModelBuilder b) => b.HasDefaultSchema(Schema);
}
