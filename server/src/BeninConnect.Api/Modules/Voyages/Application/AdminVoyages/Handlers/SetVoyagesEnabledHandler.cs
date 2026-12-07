using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.AdminVoyages.Handlers;

public sealed class SetVoyagesEnabledHandler(IVoyagesDb db, IAdminSession admin, TimeProvider clock) : IRequestHandler<SetVoyagesEnabledCommand, VoyagesSettingsDto>
{
    public async Task<VoyagesSettingsDto> Handle(SetVoyagesEnabledCommand c, CancellationToken ct)
    {
        var who = await admin.GetAsync(ct);
        if (who.Role is not ("SuperAdmin" or "Admin"))
        {
            throw new ForbiddenException("Seuls les administrateurs affichent ou masquent le module Voyages.");
        }

        var settings = await db.Settings.FirstOrDefaultAsync(x => x.Id == VoyagesSettings.SingletonId, ct);
        if (settings is null)
        {
            settings = VoyagesSettings.CreateDefault();
            db.Settings.Add(settings);
        }

        settings.SetEnabled(c.Enabled, who.DisplayName, clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        await admin.LogAsync(c.Enabled ? "Module Voyages affiché" : "Module Voyages masqué", "VoyagesSettings", null,
            c.Enabled ? "Visible dans l'application" : "Masqué dans l'application", ct);
        return new VoyagesSettingsDto(settings.Enabled, settings.UpdatedAt, settings.UpdatedBy);
    }
}
