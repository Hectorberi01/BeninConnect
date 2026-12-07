using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;

namespace BeninConnect.Modules.Administration.Application;

public sealed class ExportCsvHandler(IAdminSession admin, TimeProvider clock, IEnumerable<IAdminExport> exports) : IRequestHandler<ExportCsvQuery, CsvFile>
{
    public async Task<CsvFile> Handle(ExportCsvQuery request, CancellationToken ct)
    {
        var export = exports.FirstOrDefault(e => e.Kind == request.Kind) ?? throw new DomainException("Export inconnu.");
        var rows = await export.RowsAsync(ct);
        await admin.LogAsync("Export CSV", "Export", null, $"{request.Kind} ({rows.Count - 1} lignes)", ct);
        return new CsvFile($"beninconnect-{request.Kind}-{clock.GetUtcNow():yyyy-MM-dd}.csv", Csv.Write(rows));
    }
}
