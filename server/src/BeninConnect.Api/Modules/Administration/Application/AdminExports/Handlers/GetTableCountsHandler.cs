using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Administration.Application;

public sealed class GetTableCountsHandler(TableCounts tables) : IRequestHandler<GetTableCountsQuery, IReadOnlyList<LabelCount>>
{
    public Task<IReadOnlyList<LabelCount>> Handle(GetTableCountsQuery request, CancellationToken ct) => tables.CountAsync(ct);
}
