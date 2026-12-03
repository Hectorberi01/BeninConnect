using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Shared.Infrastructure.Outbox;

/// <summary>Schéma « outbox » : événements d'intégration de tous les modules, en attente ou distribués.</summary>
public sealed class OutboxDbContext(DbContextOptions<OutboxDbContext> options) : ModuleDbContext(options, OutboxDbContext.SchemaName)
{
    public const string SchemaName = "outbox";

    public DbSet<OutboxMessage> Messages => Set<OutboxMessage>();

    protected override void OnModelCreating(ModelBuilder b)
    {
        base.OnModelCreating(b);
        b.Entity<OutboxMessage>(e =>
        {
            e.HasRowVersion();
            e.ToTable("messages");
            e.HasKey(x => x.Id);
            e.Property(x => x.Id).ValueGeneratedNever();
            e.Property(x => x.Type).HasMaxLength(300);
            e.Property(x => x.Payload).HasColumnType("jsonb");
            e.Property(x => x.LastError).HasMaxLength(2000);
            e.HasIndex(x => new { x.ProcessedAt, x.NextAttemptAt });
        });
    }
}
