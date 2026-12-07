using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.AdminVoyages.Handlers;

public sealed class GetVoyagesSettingsHandler(IVoyagesDb db) : IRequestHandler<GetVoyagesSettingsQuery, VoyagesSettingsDto>
{
    public async Task<VoyagesSettingsDto> Handle(GetVoyagesSettingsQuery q, CancellationToken ct)
    {
        var s = await db.Settings.AsNoTracking().FirstOrDefaultAsync(x => x.Id == VoyagesSettings.SingletonId, ct);
        return new VoyagesSettingsDto(s?.Enabled ?? false, s?.UpdatedAt, s?.UpdatedBy);
    }
}
