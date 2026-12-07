using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Application.Queries;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.AdminExports.Handlers;

public sealed class GetTableCountsHandler(TableCounts tables) : IRequestHandler<GetTableCountsQuery, IReadOnlyList<LabelCount>>
{
    public Task<IReadOnlyList<LabelCount>> Handle(GetTableCountsQuery request, CancellationToken ct) => tables.CountAsync(ct);
}
