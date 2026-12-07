using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.Queries;

/// <summary>Kind : nom d'un export (IAdminExport.Kind) : members, communities, events, activity.</summary>
public sealed record ExportCsvQuery(string Kind) : IQuery<CsvFile>;

public sealed record GetTableCountsQuery : IQuery<IReadOnlyList<LabelCount>>;
