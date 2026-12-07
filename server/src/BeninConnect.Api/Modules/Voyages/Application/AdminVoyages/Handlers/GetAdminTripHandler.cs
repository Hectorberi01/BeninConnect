using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.AdminVoyages.Handlers;

public sealed class GetAdminTripHandler(AdminVoyageViews adminViews) : IRequestHandler<GetAdminTripQuery, AdminTripDetailDto>
{
    public async Task<AdminTripDetailDto> Handle(GetAdminTripQuery q, CancellationToken ct) => await adminViews.DetailAsync(q.Id, ct);
}
