using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed record VoyagesStatusDto(bool Enabled);

/// <summary>Module activé par l'équipe : affiché dans l'application et utilisable.</summary>
public sealed record GetVoyagesStatusQuery : IQuery<VoyagesStatusDto>;

public sealed class GetVoyagesStatusHandler(VoyagesAvailability voyagesAvailability) : IRequestHandler<GetVoyagesStatusQuery, VoyagesStatusDto>
{
    public async Task<VoyagesStatusDto> Handle(GetVoyagesStatusQuery request, CancellationToken ct) => new(await voyagesAvailability.IsEnabledAsync(ct));
}
