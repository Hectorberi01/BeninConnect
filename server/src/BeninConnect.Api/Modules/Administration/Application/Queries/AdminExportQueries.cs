using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

/// <summary>Kind : nom d'un export (IAdminExport.Kind) : members, communities, events, activity.</summary>
public sealed record ExportCsvQuery(string Kind) : IQuery<CsvFile>;

public sealed record GetTableCountsQuery : IQuery<IReadOnlyList<LabelCount>>;
