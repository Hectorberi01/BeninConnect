using BeninConnect.Modules.Voyages.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Voyages.Application.Abstractions;

/// <summary>Activation du module par l'équipe.</summary>
public sealed class VoyagesAvailability(IVoyagesDb db)
{
    /// <summary>Module activé par l'équipe (absent = désactivé).</summary>
    public async Task<bool> IsEnabledAsync(CancellationToken ct) =>
        await db.Settings.AsNoTracking().Where(s => s.Id == VoyagesSettings.SingletonId).Select(s => s.Enabled).FirstOrDefaultAsync(ct);
}
