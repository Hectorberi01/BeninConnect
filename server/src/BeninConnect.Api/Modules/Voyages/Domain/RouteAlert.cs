using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Voyages.Domain;

/// <summary>Alerte de trajet : le membre est prévenu dès qu'un trajet correspondant est publié.</summary>
public sealed class RouteAlert
{
    private RouteAlert()
    {
    }

    public Guid Id { get; private set; }
    public Guid UserId { get; private set; }
    public string FromCountry { get; private set; } = string.Empty;
    public string? FromCity { get; private set; }
    public string? FromCityKey { get; private set; }
    public string ToCountry { get; private set; } = string.Empty;
    public string? ToCity { get; private set; }
    public string? ToCityKey { get; private set; }
    public DateOnly? After { get; private set; }
    public DateOnly? Before { get; private set; }
    public DateTimeOffset CreatedAt { get; private set; }
    public DateTimeOffset? LastNotifiedAt { get; private set; }

    public static RouteAlert Create(Guid userId, string fromCountry, string? fromCity, string toCountry, string? toCity, DateOnly? after, DateOnly? before,
        DateTimeOffset now)
    {
        if (after is { } a && before is { } b && b < a)
        {
            throw new DomainException("Période invalide : la fin précède le début.");
        }

        if (before is { } end && end < Trip.Today(now))
        {
            throw new DomainException("Période déjà passée.");
        }

        var from = string.IsNullOrWhiteSpace(fromCity) ? null : VoyageRules.City(fromCity, "Départ");
        var to = string.IsNullOrWhiteSpace(toCity) ? null : VoyageRules.City(toCity, "Arrivée");
        return new RouteAlert
        {
            Id = Guid.CreateVersion7(now),
            UserId = userId,
            FromCountry = VoyageRules.Country(fromCountry, "Départ"),
            FromCity = from,
            FromCityKey = from is null ? null : VoyageRules.CityKey(from),
            ToCountry = VoyageRules.Country(toCountry, "Arrivée"),
            ToCity = to,
            ToCityKey = to is null ? null : VoyageRules.CityKey(to),
            After = after,
            Before = before,
            CreatedAt = now
        };
    }

    public bool Matches(Trip trip) =>
        trip.FromCountry == FromCountry && trip.ToCountry == ToCountry
        && (FromCityKey is null || FromCityKey == trip.FromCityKey) && (ToCityKey is null || ToCityKey == trip.ToCityKey)
        && (After is null || trip.DepartureDate >= After) && (Before is null || trip.DepartureDate <= Before);

    public void MarkNotified(DateTimeOffset now) => LastNotifiedAt = now;
}
