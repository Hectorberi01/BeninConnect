using BeninConnect.Modules.Voyages.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Voyages.Application;

/// <summary>Modération des voyages (permission ContentModerate) : trajets, litiges, signalements, avis. Chaque décision est journalisée. Outils communs à ses handlers.</summary>
/// <summary>Signalements d'un contenu clos d'un coup (décision de la console).</summary>
public sealed class VoyageReportsCloser(IVoyagesDb db)
{
    public async Task CloseReportsAsync(VoyageReportTarget target, Guid id, string decision, CancellationToken ct)
    {
        foreach (var report in await db.Reports.Where(r => r.TargetType == target && r.TargetId == id && !r.Handled).ToListAsync(ct))
        {
            report.Close(decision);
        }
    }
}
