using BeninConnect.Modules.Events.Contracts;

namespace BeninConnect.Modules.Administration.Application.AdminExports;

public sealed class EventsExport(IEventsModule events) : IAdminExport
{
    public string Kind => "events";

    public async Task<List<string[]>> RowsAsync(CancellationToken ct)
    {
        var list = await events.GetExportRowsAsync(ct);
        return [["Événement", "Catégorie", "Ville", "Pays", "Début", "Fin", "Capacité", "Participants", "Taux de remplissage"],
            .. list.Select(e => new[] { e.Title, e.Category, e.City, e.Country, Csv.Date(e.StartsAt), Csv.Date(e.EndsAt), e.Capacity?.ToString() ?? "illimitée",
                e.Participants.ToString(), e.Capacity is > 0 ? $"{100 * e.Participants / e.Capacity}%" : "" })];
    }
}
