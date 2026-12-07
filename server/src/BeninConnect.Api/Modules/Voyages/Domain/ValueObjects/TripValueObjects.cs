using BeninConnect.Modules.Voyages.Domain.Enums;

namespace BeninConnect.Modules.Voyages.Domain.ValueObjects;

/// <summary>Saisie d'un trajet par le voyageur.</summary>
public sealed record TripDetails(
    string FromCountry, string FromCity, string ToCountry, string ToCity, DateOnly DepartureDate, decimal CapacityKg, decimal? PricePerKg,
    string? Currency, IReadOnlyList<ParcelCategory> AcceptedCategories, string? DropOffZones, string? Notes);
