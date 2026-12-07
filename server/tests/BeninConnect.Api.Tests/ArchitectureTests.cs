using System.Text.RegularExpressions;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Contracts.Events;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Api.Tests;

/// <summary>
/// Frontières du monolithe modulaire (vérifiées sur le code source) : un module ne voit des autres que leurs Contracts,
/// et chaque module respecte la Clean Architecture (Domain ← Application ← Infrastructure / Api).
/// Shared.Domain est utilisable partout, Shared.Application partout sauf dans Domain ; Shared.Infrastructure et Shared.Api seulement dans les couches du même nom.
/// </summary>
public sealed partial class ArchitectureTests
{
    private static readonly string[] Layers = ["Contracts", "Domain", "Application", "Infrastructure", "Api"];

    private static readonly string ApiRoot = FindApiRoot();

    private static string FindApiRoot()
    {
        for (var dir = new DirectoryInfo(AppContext.BaseDirectory); dir is not null; dir = dir.Parent)
        {
            var candidate = Path.Combine(dir.FullName, "server", "src", "BeninConnect.Api");
            if (Directory.Exists(candidate))
            {
                return candidate;
            }
        }

        throw new DirectoryNotFoundException("server/src/BeninConnect.Api introuvable.");
    }

    private static IEnumerable<string> Modules => Directory.GetDirectories(Path.Combine(ApiRoot, "Modules")).Select(Path.GetFileName)!;

    private static IEnumerable<(string File, string Reference)> References(string folder) =>
        Directory.EnumerateFiles(folder, "*.cs", SearchOption.AllDirectories)
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}Migrations{Path.DirectorySeparatorChar}"))
            .SelectMany(f => ReferenceRegex().Matches(File.ReadAllText(f)).Select(m => (Path.GetRelativePath(ApiRoot, f), m.Value)));

    [GeneratedRegex(@"BeninConnect\.Modules\.\w+\.\w+|BeninConnect\.Shared\.\w+|Microsoft\.EntityFrameworkCore|Microsoft\.AspNetCore")]
    private static partial Regex ReferenceRegex();

    [GeneratedRegex(@"\b(DbContext|ChangeTracker|EntityEntry|EntityState)\b")]
    private static partial Regex EfTrackingRegex();

    [GeneratedRegex(@"\bDateTime(Offset)?\.(Utc)?Now\b")]
    private static partial Regex SystemClockRegex();

    [GeneratedRegex(@"\bbus\.PublishAsync\(|[Nn]otifier\.Notify\w*Async\(")]
    private static partial Regex PublishRegex();

    [GeneratedRegex(@"(?<![\w.])(Contracts|Application|Infrastructure|Api)\.[A-Z]")]
    private static partial Regex OuterLayerNameRegex();

    [GeneratedRegex(@"SaveChangesAsync\(|Store\.SaveAsync\(")]
    private static partial Regex SaveRegex();

    [GeneratedRegex(@"\r?\n    \}\r?\n")]
    private static partial Regex MemberEndRegex();

    [GeneratedRegex(@"^(?:(?:public|internal|sealed|static|abstract|partial|readonly)\s+)*(record|class|interface|enum|struct)\s+(\w+)", RegexOptions.Multiline)]
    private static partial Regex TopLevelTypeRegex();

    [GeneratedRegex(@"^namespace\s+([\w.]+)", RegexOptions.Multiline)]
    private static partial Regex NamespaceRegex();

    /// <summary>Application ne connaît que ses ports : ni DbContext ni suivi EF (IModuleDb.DiscardChanges / ClearTracking).</summary>
    [Fact]
    public void Application_does_not_use_ef_change_tracking()
    {
        var violations = Modules
            .SelectMany(module => Directory.EnumerateFiles(Path.Combine(ApiRoot, "Modules", module, "Application"), "*.cs", SearchOption.AllDirectories))
            .Where(f => EfTrackingRegex().IsMatch(File.ReadAllText(f)))
            .Select(f => Path.GetRelativePath(ApiRoot, f));
        Assert.Empty(violations);
    }

    /// <summary>
    /// Un événement publié après le dernier enregistrement d'une méthode (SaveChangesAsync, xxxStore.SaveAsync) sort de la transaction (perdu si le processus s'arrête).
    /// Contrôle des sources ; Outbox:StrictOrdering vérifie aussi les appels indirects pendant les tests.
    /// </summary>
    [Fact]
    public void Events_are_published_before_the_last_save()
    {
        var violations = Modules
            .SelectMany(m => Directory.EnumerateFiles(Path.Combine(ApiRoot, "Modules", m, "Application"), "*.cs", SearchOption.AllDirectories))
            .SelectMany(f => MemberEndRegex().Split(File.ReadAllText(f)).Select(member => (File: f, Member: member)))
            .Where(x => SaveRegex().Matches(x.Member).LastOrDefault() is { } save && PublishRegex().IsMatch(x.Member[save.Index..]))
            .Select(x => Path.GetRelativePath(ApiRoot, x.File))
            .Distinct();
        Assert.Empty(violations);
    }

    /// <summary>L'heure vient de TimeProvider (fixable dans les tests) ; seule la couche Api (racine de composition) lit l'horloge système.</summary>
    [Fact]
    public void Only_the_composition_root_reads_the_system_clock()
    {
        var folders = Modules.SelectMany(m => Layers.Where(l => l != "Api").Select(l => Path.Combine(ApiRoot, "Modules", m, l)))
            .Append(Path.Combine(ApiRoot, "Shared")).Append(Path.Combine(ApiRoot, "BackgroundJobs"));
        var violations = folders.Where(Directory.Exists)
            .SelectMany(folder => Directory.EnumerateFiles(folder, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}Migrations{Path.DirectorySeparatorChar}") && SystemClockRegex().IsMatch(File.ReadAllText(f)))
            .Select(f => Path.GetRelativePath(ApiRoot, f));
        Assert.Empty(violations);
    }

    /// <summary>Un record ne partage pas son fichier avec une classe : rangé dans Commands, Queries, Dtos, Requests, Events ou ValueObjects.</summary>
    [Fact]
    public void Records_are_not_declared_next_to_other_types()
    {
        var violations = new[] { "Modules", "Shared", "Host", "BackgroundJobs" }
            .SelectMany(folder => Directory.EnumerateFiles(Path.Combine(ApiRoot, folder), "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}Migrations{Path.DirectorySeparatorChar}"))
            .Where(f => TopLevelTypeRegex().Matches(File.ReadAllText(f)).Select(m => m.Groups[1].Value == "record").Distinct().Count() > 1)
            .Select(f => Path.GetRelativePath(ApiRoot, f));
        Assert.Empty(violations);
    }

    /// <summary>Une classe, une interface ou un enum par fichier (les déclarations partial d'un même type sont admises).</summary>
    [Fact]
    public void One_type_per_file()
    {
        var violations = new[] { "Modules", "Shared", "Host", "BackgroundJobs" }
            .SelectMany(folder => Directory.EnumerateFiles(Path.Combine(ApiRoot, folder), "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}Migrations{Path.DirectorySeparatorChar}"))
            .Where(f => TopLevelTypeRegex().Matches(File.ReadAllText(f)).Where(m => m.Groups[1].Value != "record").Select(m => m.Groups[2].Value).Distinct().Count() > 1)
            .Select(f => Path.GetRelativePath(ApiRoot, f));
        Assert.Empty(violations);
    }

    /// <summary>Le namespace suit le dossier, racine BeninConnect (migrations EF exclues).</summary>
    [Fact]
    public void Namespaces_follow_folders()
    {
        var violations = new[] { "Modules", "Shared", "Host", "BackgroundJobs" }
            .SelectMany(folder => Directory.EnumerateFiles(Path.Combine(ApiRoot, folder), "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}Migrations{Path.DirectorySeparatorChar}"))
            .Select(f => (File: Path.GetRelativePath(ApiRoot, f), Namespace: NamespaceRegex().Match(File.ReadAllText(f)).Groups[1].Value))
            .Where(x => x.Namespace != "BeninConnect." + Path.GetDirectoryName(x.File)!.Replace(Path.DirectorySeparatorChar, '.'))
            .Select(x => $"{x.File} : {x.Namespace}");
        Assert.Empty(violations);
    }

    [Fact]
    public void Every_module_has_the_five_layers()
    {
        Assert.Equal(14, Modules.Count());
        var missing = Modules.SelectMany(m => Layers.Where(l => !Directory.Exists(Path.Combine(ApiRoot, "Modules", m, l))).Select(l => $"{m}/{l}"));
        Assert.Empty(missing);
    }

    [Fact]
    public void Modules_only_see_the_contracts_of_other_modules()
    {
        var violations = Modules.SelectMany(module => References(Path.Combine(ApiRoot, "Modules", module))
            .Where(r => r.Reference.StartsWith("BeninConnect.Modules.", StringComparison.Ordinal))
            .Where(r => r.Reference.Split('.')[2] != module && !r.Reference.EndsWith(".Contracts", StringComparison.Ordinal))
            .Select(r => $"{r.File} → {r.Reference}"));
        Assert.Empty(violations.Distinct());
    }

    [Theory]
    [InlineData("Contracts", new[] { "Domain", "Application", "Infrastructure", "Api" })]
    [InlineData("Domain", new[] { "Contracts", "Application", "Infrastructure", "Api" })]
    [InlineData("Application", new[] { "Infrastructure", "Api" })]
    [InlineData("Infrastructure", new[] { "Api" })]
    public void Layers_depend_inwards_only(string layer, string[] forbidden)
    {
        var violations = Modules.SelectMany(module => References(Path.Combine(ApiRoot, "Modules", module, layer))
            .Where(r => forbidden.Any(f => r.Reference == $"BeninConnect.Modules.{module}.{f}" || ((f is "Infrastructure" or "Api" || (f == "Application" && layer == "Domain")) && r.Reference == $"BeninConnect.Shared.{f}")))
            .Select(r => $"{r.File} → {r.Reference}"));
        Assert.Empty(violations.Distinct());
    }

    /// <summary>Le domaine ne nomme aucune autre couche, même par un nom relatif (Contracts.FeedLimits) qui échappe aux using.</summary>
    [Fact]
    public void Domain_does_not_name_outer_layers()
    {
        var violations = Modules
            .SelectMany(m => Directory.EnumerateFiles(Path.Combine(ApiRoot, "Modules", m, "Domain"), "*.cs", SearchOption.AllDirectories))
            .SelectMany(f => File.ReadLines(f)
                .Where(line => !line.TrimStart().StartsWith("//", StringComparison.Ordinal) && OuterLayerNameRegex().IsMatch(line))
                .Select(line => $"{Path.GetRelativePath(ApiRoot, f)} : {line.Trim()}"));
        Assert.Empty(violations);
    }

    [Fact]
    public void Domain_does_not_depend_on_frameworks()
    {
        var violations = Modules.SelectMany(module => References(Path.Combine(ApiRoot, "Modules", module, "Domain"))
            .Where(r => r.Reference.StartsWith("Microsoft.", StringComparison.Ordinal))
            .Select(r => $"{r.File} → {r.Reference}"));
        Assert.Empty(violations.Distinct());
    }

    /// <summary>Un module qui efface des données à la suppression d'un compte les déclare aussi pour la réconciliation (identity.orphan-member-data).</summary>
    [Fact]
    public void Modules_erasing_member_data_declare_their_member_references()
    {
        static string? ModuleOf(Type t) => t.Namespace?.Split('.') is ["BeninConnect", "Modules", var module, ..] ? module : null;
        var types = typeof(IMemberReferences).Assembly.GetTypes().Where(t => t is { IsClass: true, IsAbstract: false }).ToList();
        var erasing = types.Where(t => typeof(IIntegrationEventHandler<MemberDeleted>).IsAssignableFrom(t)).Select(ModuleOf).Distinct();
        var declaring = types.Where(t => typeof(IMemberReferences).IsAssignableFrom(t)).Select(ModuleOf).ToHashSet();
        Assert.Empty(erasing.Where(m => !declaring.Contains(m)));
    }

    [Fact]
    public void Shared_knows_no_module()
    {
        var violations = References(Path.Combine(ApiRoot, "Shared")).Where(r => r.Reference.StartsWith("BeninConnect.Modules.", StringComparison.Ordinal));
        Assert.Empty(violations.Select(r => $"{r.File} → {r.Reference}").Distinct());
    }

    [Fact]
    public void Background_jobs_only_see_module_contracts()
    {
        var violations = References(Path.Combine(ApiRoot, "BackgroundJobs"))
            .Where(r => (r.Reference.StartsWith("BeninConnect.Modules.", StringComparison.Ordinal) && !r.Reference.EndsWith(".Contracts", StringComparison.Ordinal))
                        || r.Reference is "BeninConnect.Shared.Infrastructure" || r.Reference.StartsWith("Microsoft.EntityFrameworkCore", StringComparison.Ordinal))
            .Select(r => $"{r.File} → {r.Reference}");
        Assert.Empty(violations.Distinct());
    }
}
