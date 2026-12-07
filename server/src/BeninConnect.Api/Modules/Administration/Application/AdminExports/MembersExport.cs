using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Identity.Contracts;

namespace BeninConnect.Modules.Administration.Application.AdminExports;

public sealed class MembersExport(IMemberAdministration memberAdmin, IFeedStatistics feedStatistics, ICommunityAdministration communityAdmin) : IAdminExport
{
    public string Kind => "members";

    public async Task<List<string[]>> RowsAsync(CancellationToken ct)
    {
        var users = await memberAdmin.GetExportRowsAsync(ct);
        var posts = await feedStatistics.CountPostsByAuthorAsync(null, ct);
        var memberships = await communityAdmin.CountMembershipsByUserAsync(ct);
        return [["Prénom", "Nom", "Email", "Pays", "Ville", "Inscription", "Email vérifié", "Suspendu", "Publications", "Communautés"],
            .. users.Select(u => new[] { u.FirstName, u.LastName, u.Email, u.Country, u.City, Csv.Date(u.JoinedAt), u.IsEmailVerified ? "oui" : "non",
                u.IsSuspended ? "oui" : "non", posts.GetValueOrDefault(u.Id).ToString(), memberships.GetValueOrDefault(u.Id).ToString() })];
    }
}
