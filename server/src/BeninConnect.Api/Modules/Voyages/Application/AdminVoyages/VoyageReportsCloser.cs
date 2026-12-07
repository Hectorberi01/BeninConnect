using BeninConnect.Modules.Voyages.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Domain.Enums;

namespace BeninConnect.Modules.Voyages.Application.AdminVoyages;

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
