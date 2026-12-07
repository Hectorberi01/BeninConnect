using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class GetVoyagesStatusHandler(VoyagesAvailability voyagesAvailability) : IRequestHandler<GetVoyagesStatusQuery, VoyagesStatusDto>
{
    public async Task<VoyagesStatusDto> Handle(GetVoyagesStatusQuery request, CancellationToken ct) => new(await voyagesAvailability.IsEnabledAsync(ct));
}
