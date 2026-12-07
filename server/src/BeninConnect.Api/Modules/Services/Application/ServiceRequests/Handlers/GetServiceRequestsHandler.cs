using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.ServiceRequests.Handlers;

public sealed class GetServiceRequestsHandler(IServicesDb db, ICurrentUser me, ServiceRequestViews requestViews) : IRequestHandler<GetServiceRequestsQuery, IReadOnlyList<RequestDto>>
{
    public async Task<IReadOnlyList<RequestDto>> Handle(GetServiceRequestsQuery r, CancellationToken ct)
    {
        var query = r.Role == RequestRole.Provider ? db.Requests.Where(x => x.ProviderUserId == me.Id) : db.Requests.Where(x => x.ClientId == me.Id);
        var list = await query.AsNoTracking().OrderByDescending(x => x.CreatedAt).Take(200).ToListAsync(ct);
        return await requestViews.DescribeAsync(list, ct);
    }
}
