using System.Collections;
using System.Reflection;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Api.Tests;

/// <summary>
/// Règles vérifiées sur l'assembly compilé (types réels, paramètres des endpoints et des constructeurs).
/// Chaque règle a une liste d'écarts connus (audit du 03/12/2026) : un nouvel écart fait échouer le test,
/// et un écart corrigé aussi, tant qu'il n'est pas retiré de la liste. La liste ne peut donc que diminuer.
/// </summary>
public sealed partial class ArchitectureTests
{
    private const BindingFlags Declared = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.Static | BindingFlags.DeclaredOnly;

    private static readonly Type[] ApiTypes = LoadTypes();

    private static Type[] LoadTypes()
    {
        try
        {
            return typeof(Program).Assembly.GetTypes();
        }
        catch (ReflectionTypeLoadException e)
        {
            return e.Types.OfType<Type>().ToArray();
        }
    }

    /// <summary>« BeninConnect.Modules.Feed.Api.SharePage » → « Api ».</summary>
    private static string? LayerOf(Type t) => t.Namespace?.Split('.') is ["BeninConnect", "Modules", _, var layer, ..] ? layer : null;

    private static string NameOf(Type t) => t.FullName!.Replace("BeninConnect.Modules.", "", StringComparison.Ordinal);

    /// <summary>Type déclarant de plus haut niveau (une lambda est compilée dans une classe imbriquée).</summary>
    private static Type Owner(Type t)
    {
        while (t.DeclaringType is { } parent)
        {
            t = parent;
        }

        return t;
    }

    private static bool IsGenerated(Type t) => t.Name.Contains('<');

    private static IEnumerable<Type> Flatten(Type t)
    {
        yield return t;
        if (t.HasElementType)
        {
            foreach (var e in Flatten(t.GetElementType()!))
            {
                yield return e;
            }
        }

        if (t.IsGenericType)
        {
            foreach (var e in t.GetGenericArguments().SelectMany(Flatten))
            {
                yield return e;
            }
        }
    }

    /// <summary>
    /// Types injectés : paramètres des constructeurs et des méthodes (lambdas d'endpoints comprises), champs et propriétés déclarés.
    /// Les retours sont ignorés (fabriques DI « sp => sp.GetRequiredService&lt;XDbContext&gt;() »).
    /// </summary>
    private static IEnumerable<Type> SignatureTypes(Type t) =>
        t.GetConstructors(Declared).SelectMany(c => c.GetParameters()).Select(p => p.ParameterType)
            .Concat(t.GetMethods(Declared).SelectMany(m => m.GetParameters()).Select(p => p.ParameterType))
            .Concat(IsGenerated(t) ? Enumerable.Empty<Type>() : t.GetFields(Declared).Where(f => !f.Name.Contains('<')).Select(f => f.FieldType))
            .Concat(t.GetProperties(Declared).Select(p => p.PropertyType))
            .SelectMany(Flatten);

    private static void AssertBaseline(IEnumerable<string> found, string[] knownGaps, string rule)
    {
        var actual = found.Distinct().Order(StringComparer.Ordinal).ToList();
        var added = actual.Except(knownGaps).ToList();
        var fixedGaps = knownGaps.Except(actual).ToList();
        Assert.True(added.Count == 0, $"{rule} — nouvel écart : {string.Join(", ", added)}");
        Assert.True(fixedGaps.Count == 0, $"{rule} — écart corrigé, retirez-le de la liste : {string.Join(", ", fixedGaps)}");
    }

    /// <summary>Un endpoint passe par ISender : ni DbContext, ni port IXxxDb de la couche Application.</summary>
    [Fact]
    public void Api_does_not_access_the_database()
    {
        static bool IsDatabase(Type t) =>
            typeof(DbContext).IsAssignableFrom(t)
            || (t.IsInterface && t.Name.StartsWith('I') && t.Name.EndsWith("Db", StringComparison.Ordinal) && t.Namespace?.EndsWith(".Application", StringComparison.Ordinal) == true);

        var found = ApiTypes.Where(t => LayerOf(t) == "Api" && SignatureTypes(t).Any(IsDatabase)).Select(t => NameOf(Owner(t)));
        AssertBaseline(found, [], "Accès base depuis Api");
    }

    /// <summary>Un hub SignalR est un point d'entrée : il vit dans Api.</summary>
    [Fact]
    public void SignalR_hubs_live_in_the_api_layer()
    {
        static bool IsHub(Type t)
        {
            for (var b = t.BaseType; b is not null; b = b.BaseType)
            {
                if (b.FullName?.StartsWith("Microsoft.AspNetCore.SignalR.Hub", StringComparison.Ordinal) == true)
                {
                    return true;
                }
            }

            return false;
        }

        var found = ApiTypes.Where(t => IsHub(t) && LayerOf(t) != "Api").Select(NameOf);
        AssertBaseline(found, ["Messaging.Infrastructure.Realtime.ChatHub"], "Hub hors de Api");
    }

    /// <summary>Une entité n'expose pas de collection modifiable : champ privé + IReadOnlyList / IReadOnlyCollection.</summary>
    [Fact]
    public void Domain_entities_do_not_expose_mutable_collections()
    {
        static bool IsMutable(Type t) =>
            t.IsArray
            || (t.IsGenericType && t.GetGenericTypeDefinition() is var g
                && (g == typeof(List<>) || g == typeof(HashSet<>) || g == typeof(Dictionary<,>)
                    || g == typeof(ICollection<>) || g == typeof(IList<>) || g == typeof(ISet<>) || g == typeof(IDictionary<,>)));

        var entities = ApiTypes.Where(t => t is { IsClass: true } && !IsGenerated(t) && t.GetMethod("<Clone>$") is null // records exclus
                                           && (LayerOf(t) == "Domain" || t.Namespace == "BeninConnect.Shared.Domain"));
        var found = entities.SelectMany(t => t.GetProperties(BindingFlags.Public | BindingFlags.Instance | BindingFlags.DeclaredOnly)
            .Where(p => IsMutable(p.PropertyType)).Select(p => $"{NameOf(t)}.{p.Name}"));
        AssertBaseline(found,
        [
            "Administration.Domain.HomeBanner.Actions",
            "Editorial.Domain.ContentCandidate.Images",
            "Feed.Domain.Comment.MentionIds",
            "Feed.Domain.Post.Images",
            "Feed.Domain.Post.MentionIds",
            "Feed.Domain.Post.Tags",
            "Identity.Domain.User.Interests",
            "Jobs.Domain.JobSettings.AlertKeywords",
            "Jobs.Domain.JobSourceConfig.Searches",
            "Notifications.Domain.PushDevice.MutedCategories",
            "Services.Domain.ServiceOffering.Images",
            "Services.Domain.ServicesSettings.AlertKeywords",
            "Voyages.Domain.Trip.AcceptedCategories",
        ], "Collection modifiable exposée par le domaine");
    }

    /// <summary>
    /// Un port IXxxDb n'expose que des racines d'agrégat : pas de DbSet pour une entité déjà accessible
    /// par la collection d'une autre entité du même port (elle se modifie par sa racine).
    /// </summary>
    [Fact]
    public void Database_ports_only_expose_aggregate_roots()
    {
        static Type? ElementOf(Type t) =>
            t != typeof(string) && t.IsGenericType && t.GetGenericArguments().Length == 1 && typeof(IEnumerable).IsAssignableFrom(t)
                ? t.GetGenericArguments()[0]
                : null;

        var found = new List<string>();
        foreach (var port in ApiTypes.Where(t => t.IsInterface && LayerOf(t) == "Application" && t.Name.StartsWith('I') && t.Name.EndsWith("Db", StringComparison.Ordinal)))
        {
            var sets = port.GetProperties()
                .Where(p => p.PropertyType.IsGenericType && p.PropertyType.GetGenericTypeDefinition() == typeof(DbSet<>))
                .ToDictionary(p => p.PropertyType.GetGenericArguments()[0], p => p.Name);
            var children = sets.Keys.SelectMany(e => e.GetProperties(BindingFlags.Public | BindingFlags.Instance))
                .Select(p => ElementOf(p.PropertyType)).OfType<Type>().ToHashSet();
            found.AddRange(sets.Where(s => children.Contains(s.Key)).Select(s => $"{NameOf(port)}.{s.Value}"));
        }

        AssertBaseline(found,
        [
            "AppVersionManagement.Application.IAppVersionsDb.Recipients",
            "Voyages.Application.IVoyagesDb.Bookings",
        ], "Entité enfant exposée par un port IXxxDb");
    }

    /// <summary>L'implémentation d'un contrat placée dans Infrastructure ne fait pas de cas d'usage : ni bus d'événements, ni médiateur.</summary>
    [Fact]
    public void Contract_implementations_in_infrastructure_do_not_orchestrate_use_cases()
    {
        var found = ApiTypes
            .Where(t => t.IsClass && LayerOf(t) == "Infrastructure"
                        && t.GetInterfaces().Any(i => i.Namespace?.EndsWith(".Contracts", StringComparison.Ordinal) == true && i.Name.EndsWith("Module", StringComparison.Ordinal)))
            .Where(t => t.GetConstructors().SelectMany(c => c.GetParameters()).Any(p => p.ParameterType == typeof(IEventBus) || p.ParameterType == typeof(ISender)))
            .Select(NameOf);
        AssertBaseline(found, [], "Cas d'usage dans une implémentation de contrat (Infrastructure)");
    }

    /// <summary>Une classe = un cas d'usage : chaque classe de handler n'implémente qu'un IRequestHandler.</summary>
    [Fact]
    public void Handler_classes_handle_a_single_request()
    {
        var known = new Dictionary<string, int>(); // toutes découpées (phase 3)

        var actual = ApiTypes.Where(t => t is { IsClass: true, IsAbstract: false })
            .Select(t => (Name: NameOf(t), Count: t.GetInterfaces().Count(i => i.IsGenericType && i.GetGenericTypeDefinition() == typeof(IRequestHandler<,>))))
            .Where(x => x.Count > 1 || known.ContainsKey(x.Name))
            .ToDictionary(x => x.Name, x => x.Count);

        var grown = actual.Where(x => x.Value > known.GetValueOrDefault(x.Key, 1)).Select(x => $"{x.Key} ({x.Value})").ToList();
        var shrunk = known.Where(k => actual.GetValueOrDefault(k.Key) < k.Value).Select(k => $"{k.Key} : {k.Value} → {actual.GetValueOrDefault(k.Key)}").ToList();
        Assert.True(grown.Count == 0, $"Handlers regroupés — nouvel écart : {string.Join(", ", grown)}");
        Assert.True(shrunk.Count == 0, $"Handlers regroupés — mettez la liste à jour (0 : retirez la ligne) : {string.Join(", ", shrunk)}");
    }
}
