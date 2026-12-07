using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Events.Contracts;
using BeninConnect.Modules.Feed.Contracts;

namespace BeninConnect.Modules.Administration.Application.AdminExports;

public sealed class CommunitiesExport(ICommunityAdministration communityAdmin, IFeedStatistics feedStatistics, IEventsModule events) : IAdminExport
{
    public string Kind => "communities";

    public async Task<List<string[]>> RowsAsync(CancellationToken ct)
    {
        var list = await communityAdmin.GetExportRowsAsync(ct);
        var posts = await feedStatistics.CountPostsByCommunityAsync(ct);
        var agenda = await events.CountByCommunityAsync(ct);
        return [["Communauté", "Catégorie", "Pays", "Ville", "Visibilité", "Membres", "Publications", "Événements", "Création"],
            .. list.Select(c => new[] { c.Name, c.Category, c.Country, c.City, c.Visibility, c.Members.ToString(),
                posts.GetValueOrDefault(c.Id).ToString(), agenda.GetValueOrDefault(c.Id).ToString(), Csv.Date(c.CreatedAt) })];
    }
}
