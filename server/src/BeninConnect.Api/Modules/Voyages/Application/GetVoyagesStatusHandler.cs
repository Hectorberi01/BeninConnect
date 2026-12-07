using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class GetVoyagesStatusHandler(VoyagesAvailability voyagesAvailability) : IRequestHandler<GetVoyagesStatusQuery, VoyagesStatusDto>
{
    public async Task<VoyagesStatusDto> Handle(GetVoyagesStatusQuery request, CancellationToken ct) => new(await voyagesAvailability.IsEnabledAsync(ct));
}
