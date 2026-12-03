using System.Globalization;
using System.Text;
using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Events.Contracts;
using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Messaging.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Administration.Application;

public sealed record CsvFile(string FileName, string Content);

/// <summary>Kind : nom d'un export (IAdminExport.Kind) : members, communities, events, activity.</summary>
public sealed record ExportCsvQuery(string Kind) : IQuery<CsvFile>;

public sealed record GetTableCountsQuery : IQuery<IReadOnlyList<LabelCount>>;

public sealed class ExportCsvHandler(IAdminSession admin, TimeProvider clock, IEnumerable<IAdminExport> exports) : IRequestHandler<ExportCsvQuery, CsvFile>
{
    public async Task<CsvFile> Handle(ExportCsvQuery request, CancellationToken ct)
    {
        var export = exports.FirstOrDefault(e => e.Kind == request.Kind) ?? throw new DomainException("Export inconnu.");
        var rows = await export.RowsAsync(ct);
        await admin.LogAsync("Export CSV", "Export", null, $"{request.Kind} ({rows.Count - 1} lignes)", ct);
        return new CsvFile($"beninconnect-{request.Kind}-{clock.GetUtcNow():yyyy-MM-dd}.csv", Csv.Write(rows));
    }
}

public sealed class GetTableCountsHandler(TableCounts tables) : IRequestHandler<GetTableCountsQuery, IReadOnlyList<LabelCount>>
{
    public Task<IReadOnlyList<LabelCount>> Handle(GetTableCountsQuery request, CancellationToken ct) => tables.CountAsync(ct);
}

/// <summary>Nombre de lignes par table, fourni par chaque module (IModuleStatistics).</summary>
public sealed class TableCounts(IAdministrationDb db, IEnumerable<IModuleStatistics> statistics)
{
    public async Task<IReadOnlyList<LabelCount>> CountAsync(CancellationToken ct)
    {
        var counts = new List<LabelCount>();
        foreach (var module in statistics)
        {
            counts.AddRange(await module.CountTablesAsync(ct));
        }

        counts.Add(new("Comptes admin", await db.AdminUsers.CountAsync(ct)));
        counts.Add(new("Journal d'audit", await db.AuditEntries.CountAsync(ct)));
        return counts;
    }
}

/// <summary>Export CSV de la console (rôle Comptable) : lignes fournies par les contrats des modules. Kind : nom dans l'URL.</summary>
public interface IAdminExport
{
    string Kind { get; }

    /// <summary>Première ligne : en-têtes.</summary>
    Task<List<string[]>> RowsAsync(CancellationToken ct);
}

/// <summary>Format CSV : point-virgule + BOM UTF-8, ouverture directe dans Excel en français.</summary>
public static class Csv
{
    public static string Write(List<string[]> rows)
    {
        var sb = new StringBuilder("﻿");
        foreach (var row in rows)
        {
            sb.AppendJoin(';', row.Select(Escape)).Append("\r\n");
        }

        return sb.ToString();
    }

    public static string Escape(string value)
    {
        // Neutralise les formules (=, +, -, @) interprétées par les tableurs.
        var safe = value.Length > 0 && "=+-@".Contains(value[0]) ? "'" + value : value;
        return safe.IndexOfAny([';', '"', '\n', '\r']) >= 0 ? $"\"{safe.Replace("\"", "\"\"")}\"" : safe;
    }

    public static string Date(DateTimeOffset d) => d.ToString("yyyy-MM-dd HH:mm", CultureInfo.InvariantCulture);
}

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
