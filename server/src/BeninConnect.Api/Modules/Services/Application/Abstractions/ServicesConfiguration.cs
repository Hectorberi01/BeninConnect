using BeninConnect.Modules.Services.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Domain.Reviews;

namespace BeninConnect.Modules.Services.Application.Abstractions;

/// <summary>Catalogue créé au besoin, réglages du module, sous-catégories.</summary>
public sealed class ServicesConfiguration(IServicesDb db)
{
    public async Task EnsureCatalogAsync(CancellationToken ct)
    {
        var changed = false;
        if (!await db.Categories.AnyAsync(ct))
        {
            db.Categories.AddRange(ServiceCatalog.Create());
            changed = true;
        }

        if (!await db.Settings.AnyAsync(ct))
        {
            db.Settings.Add(ServicesSettings.CreateDefault());
            changed = true;
        }

        if (!changed)
        {
            return;
        }

        try
        {
            await db.SaveChangesAsync(ct);
        }
        catch (DbUpdateException)
        {
            // Créés en même temps par une autre requête
            db.DiscardChanges();
        }
    }

    public async Task<ServicesSettings> SettingsAsync(CancellationToken ct)
    {
        await EnsureCatalogAsync(ct);
        return await db.Settings.AsNoTracking().FirstAsync(ct);
    }

    /// <summary>Catégorie et ses sous-catégories.</summary>
    public async Task<List<Guid>> WithChildrenAsync(Guid categoryId, CancellationToken ct) =>
        await db.Categories.Where(c => c.Id == categoryId || c.ParentId == categoryId).Select(c => c.Id).ToListAsync(ct);
}
