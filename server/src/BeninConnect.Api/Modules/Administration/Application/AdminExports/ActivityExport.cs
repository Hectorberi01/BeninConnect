using System.Globalization;
using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Messaging.Contracts;

namespace BeninConnect.Modules.Administration.Application.AdminExports;

/// <summary>Activité des 90 derniers jours, par jour.</summary>
public sealed class ActivityExport(IMemberAdministration memberAdmin, IFeedStatistics feedStatistics, IMessagingModule messaging, TimeProvider clock) : IAdminExport
{
    public string Kind => "activity";

    public async Task<List<string[]>> RowsAsync(CancellationToken ct)
    {
        var since = clock.GetUtcNow().AddDays(-90);
        var signups = await memberAdmin.GetJoinDatesAsync(since, ct);
        var posts = (await feedStatistics.GetStatsAsync(since, ct)).PostedSince;
        var comments = await feedStatistics.GetCommentDatesAsync(since, ct);
        var messages = await messaging.GetMessageDatesAsync(since, ct);

        static Dictionary<DateOnly, int> ByDay(IReadOnlyList<DateTimeOffset> d) =>
            d.GroupBy(x => DateOnly.FromDateTime(x.UtcDateTime)).ToDictionary(g => g.Key, g => g.Count());
        var (s, p, c, m) = (ByDay(signups), ByDay(posts), ByDay(comments), ByDay(messages));
        var today = DateOnly.FromDateTime(clock.GetUtcNow().UtcDateTime);

        return [["Jour", "Inscriptions", "Publications", "Commentaires", "Messages"],
            .. Enumerable.Range(0, 90).Select(i => today.AddDays(-i)).Select(day => new[]
            {
                day.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture), s.GetValueOrDefault(day).ToString(), p.GetValueOrDefault(day).ToString(),
                c.GetValueOrDefault(day).ToString(), m.GetValueOrDefault(day).ToString()
            })];
    }
}
