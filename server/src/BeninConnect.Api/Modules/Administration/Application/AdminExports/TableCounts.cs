using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Administration.Application.AdminExports;

/// <summary>Nombre de lignes par table, fourni par chaque module (IModuleStatistics).</summary>
public sealed class TableCounts(IAdministrationDb db, IEnumerable<IModuleStatistics> statistics)
{
    public async Task<IReadOnlyList<LabelCount>> CountAsync(CancellationToken ct)
    {
        var counts = new List<LabelCount>();
        foreach (var module in statistics)
        {
            counts.AddRange(await module.CountTablesAsync(ct));
        }

        counts.Add(new("Comptes admin", await db.AdminUsers.CountAsync(ct)));
        counts.Add(new("Journal d'audit", await db.AuditEntries.CountAsync(ct)));
        return counts;
    }
}
