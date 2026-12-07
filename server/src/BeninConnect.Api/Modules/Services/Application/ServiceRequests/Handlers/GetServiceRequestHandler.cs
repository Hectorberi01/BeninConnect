using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.ServiceRequests.Handlers;

public sealed class GetServiceRequestHandler(IServicesDb db, ICurrentUser me, TimeProvider clock, ServiceRequestStore requestStore, ServiceRequestViews requestViews) : IRequestHandler<GetServiceRequestQuery, RequestDto>
{
    public async Task<RequestDto> Handle(GetServiceRequestQuery r, CancellationToken ct)
    {
        var request = await requestStore.MineAsync(r.Id, ct);
        if (request.ProviderUserId == me.Id && request.Status == RequestStatus.Sent)
        {
            request.MarkViewed(clock.GetUtcNow());
            await db.SaveChangesAsync(ct);
        }

        return (await requestViews.DescribeAsync([request], ct))[0];
    }
}
