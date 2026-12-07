using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Modules.Voyages.Domain.Enums;

namespace BeninConnect.Modules.Voyages.Application.Abstractions;

/// <summary>Aides de présentation (noms courts, trajets, dates, personnes).</summary>
public static class VoyagesFormat
{
    /// <summary>« Afi Kpodo » → « Afi K. » : le nom complet et les coordonnées ne sont jamais exposés.</summary>
    public static string ShortName(string? fullName)
    {
        var parts = (fullName ?? string.Empty).Split(' ', StringSplitOptions.RemoveEmptyEntries);
        return parts.Length switch
        {
            0 => "Membre",
            1 => parts[0],
            _ => $"{parts[0]} {char.ToUpperInvariant(parts[^1][0])}."
        };
    }

    public static string Route(Trip t) => $"{t.FromCity} → {t.ToCity}";

    public static string Day(DateOnly d) => d.ToString("dd/MM");

    public static string Outcome(DisputeOutcome outcome) => outcome == DisputeOutcome.Delivered ? "livraison confirmée" : "réservation annulée";

    public static async Task<IReadOnlyDictionary<Guid, PersonDto>> PeopleAsync(IMemberDirectory memberDirectory, IEnumerable<Guid> ids, CancellationToken ct)
    {
        var users = await memberDirectory.GetUsersAsync(ids.Distinct(), ct);
        return users.ToDictionary(kv => kv.Key, kv => new PersonDto(kv.Key, ShortName($"{kv.Value.FirstName} {kv.Value.LastName}"),
            kv.Value.AvatarColor, kv.Value.AvatarImage));
    }

    public static PersonDto Person(IReadOnlyDictionary<Guid, PersonDto> people, Guid id) => people.GetValueOrDefault(id) ?? new PersonDto(id, "Membre", "#2E7D5B", null);

}
