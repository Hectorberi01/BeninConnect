using System.Collections;
using System.Reflection;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Shared.Application.IntegrationEvents;
using BeninConnect.Shared.Application.Mediator;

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

    /// <summary>Contrat public d'un module : interface déclarée dans Modules/X/Contracts.</summary>
    private static bool IsModuleContract(Type t) => t.IsInterface && LayerOf(t) == "Contracts";

    /// <summary>Couche Application d'un module ou noyau Shared.Application, sous-dossiers compris.</summary>
    private static bool InApplicationLayer(Type t) =>
        LayerOf(t) == "Application" || t.Namespace?.StartsWith("BeninConnect.Shared.Application", StringComparison.Ordinal) == true;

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
            || (t.IsInterface && t.Name.StartsWith('I') && t.Name.EndsWith("Db", StringComparison.Ordinal) && InApplicationLayer(t));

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
        AssertBaseline(found, [], "Hub hors de Api");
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
                                           && (LayerOf(t) == "Domain" || t.Namespace?.StartsWith("BeninConnect.Shared.Domain", StringComparison.Ordinal) == true));
        var found = entities.SelectMany(t => t.GetProperties(BindingFlags.Public | BindingFlags.Instance | BindingFlags.DeclaredOnly)
            .Where(p => IsMutable(p.PropertyType)).Select(p => $"{NameOf(t)}.{p.Name}"));
        AssertBaseline(found, [], "Collection modifiable exposée par le domaine");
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

        AssertBaseline(found, [], "Entité enfant exposée par un port IXxxDb");
    }

    /// <summary>L'implémentation d'un contrat placée dans Infrastructure ne fait pas de cas d'usage : ni bus d'événements, ni médiateur.</summary>
    [Fact]
    public void Contract_implementations_in_infrastructure_do_not_orchestrate_use_cases()
    {
        var found = ApiTypes
            .Where(t => t.IsClass && LayerOf(t) == "Infrastructure"
                        && t.GetInterfaces().Any(IsModuleContract))
            .Where(t => t.GetConstructors().SelectMany(c => c.GetParameters()).Any(p => p.ParameterType == typeof(IEventBus) || p.ParameterType == typeof(ISender)))
            .Select(NameOf);
        AssertBaseline(found, [], "Cas d'usage dans une implémentation de contrat (Infrastructure)");
    }

    /// <summary>ISP : un contrat de module expose 6 opérations au plus ; au-delà, le découper par rôle (IMemberDirectory, IFeedModeration…).</summary>
    [Fact]
    public void Module_contracts_have_at_most_six_operations()
    {
        const int Max = 6;
        var found = ApiTypes.Where(IsModuleContract).Where(t => t.GetMethods().Length > Max).Select(t => $"{NameOf(t)} ({t.GetMethods().Length})");
        AssertBaseline(found, [], "Contrat de module trop large");
    }

    /// <summary>Api traduit HTTP en requêtes : aucun contrat de module appelé directement depuis un endpoint.</summary>
    [Fact]
    public void Api_does_not_call_module_contracts()
    {
        var found = ApiTypes.Where(t => LayerOf(t) == "Api")
            .Where(t => t.GetMethods(Declared).SelectMany(m => m.GetParameters())
                .Concat(t.GetConstructors(Declared).SelectMany(c => c.GetParameters()))
                .Any(p => IsModuleContract(p.ParameterType)))
            .Select(t => NameOf(Owner(t)));
        AssertBaseline(found, [], "Contrat de module appelé depuis Api");
    }

    /// <summary>Un DbContext n'implémente que son port IXxxDb : les autres contrats passent par un service du module.</summary>
    [Fact]
    public void DbContexts_only_implement_their_database_port()
    {
        var found = ApiTypes.Where(t => t.IsClass && typeof(DbContext).IsAssignableFrom(t))
            .SelectMany(t => t.GetInterfaces()
                .Where(i => i.Namespace?.StartsWith("BeninConnect", StringComparison.Ordinal) == true)
                .Where(i => !(i.Name.EndsWith("Db", StringComparison.Ordinal) && InApplicationLayer(i)))
                .Select(i => $"{NameOf(t)} : {i.Name}"));
        AssertBaseline(found, [], "Contrat implémenté par un DbContext");
    }

    /// <summary>Le domaine ne lit pas de contenu binaire : signatures, en-têtes et métadonnées de fichiers vont dans Infrastructure.</summary>
    [Fact]
    public void Domain_does_not_parse_binary_content()
    {
        Type[] binary = [typeof(byte[]), typeof(ReadOnlySpan<byte>), typeof(Span<byte>), typeof(Stream)];
        var found = ApiTypes.Where(t => LayerOf(t) == "Domain")
            .Where(t => t.GetMethods(Declared).SelectMany(m => m.GetParameters()).Any(p => binary.Contains(p.ParameterType)))
            .Select(t => NameOf(Owner(t)));
        AssertBaseline(found, [], "Lecture de contenu binaire dans le domaine");
    }

    /// <summary>Accès base et bus par injection : aucune méthode statique ne reçoit un port IXxxDb ou IEventBus.</summary>
    [Fact]
    public void Static_methods_do_not_receive_database_or_bus()
    {
        static bool IsPort(Type t) =>
            t == typeof(IEventBus) || (t.IsInterface && t.Name.StartsWith('I') && t.Name.EndsWith("Db", StringComparison.Ordinal) && InApplicationLayer(t));

        var found = ApiTypes.Where(t => LayerOf(t) is not null)
            .SelectMany(t => t.GetMethods(Declared).Where(m => m.IsStatic && !m.Name.Contains('<') && m.GetParameters().Any(p => IsPort(p.ParameterType)))
                .Select(m => $"{NameOf(Owner(t))}.{m.Name}"));
        AssertBaseline(found, [], "Méthode statique avec accès base ou bus");
    }

    /// <summary>Un cas d'usage n'appelle pas un autre handler : la logique commune va dans un service injecté.</summary>
    [Fact]
    public void Classes_do_not_depend_on_request_handlers()
    {
        var found = ApiTypes.Where(t => t.IsClass && LayerOf(t) is not null)
            .Where(t => t.GetConstructors().SelectMany(c => c.GetParameters())
                .Any(p => p.ParameterType.IsGenericType && p.ParameterType.GetGenericTypeDefinition() == typeof(IRequestHandler<,>)))
            .Select(NameOf);
        AssertBaseline(found, [], "Dépendance à un autre handler");
    }

    /// <summary>SRP : 7 dépendances au plus par classe d'un module (au-delà, la classe fait plusieurs choses).</summary>
    [Fact]
    public void Module_classes_have_at_most_seven_dependencies()
    {
        const int Max = 7;
        static int Services(ConstructorInfo c) => c.GetParameters().Count(p => !p.ParameterType.IsValueType && p.ParameterType != typeof(string));
        static bool IsRecord(Type t) => t.GetMethod("<Clone>$") is not null;

        var found = ApiTypes
            .Where(t => t is { IsClass: true, IsAbstract: false } && LayerOf(t) is "Application" or "Infrastructure" or "Api" && !IsGenerated(t) && !IsRecord(t))
            .Where(t => t.GetConstructors().Any(c => Services(c) > Max))
            .Select(t => $"{NameOf(t)} ({t.GetConstructors().Max(Services)})");
        AssertBaseline(found, [], "Classe avec plus de 7 dépendances");
    }

    /// <summary>Une classe = un cas d'usage : chaque classe de handler n'implémente qu'un IRequestHandler.</summary>
    [Fact]
    public void Handler_classes_handle_a_single_request()
    {
        var known = new Dictionary<string, int>();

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
