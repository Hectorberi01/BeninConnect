using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class GetAdminTripHandler(AdminVoyageViews adminViews) : IRequestHandler<GetAdminTripQuery, AdminTripDetailDto>
{
    public async Task<AdminTripDetailDto> Handle(GetAdminTripQuery q, CancellationToken ct) => await adminViews.DetailAsync(q.Id, ct);
}
