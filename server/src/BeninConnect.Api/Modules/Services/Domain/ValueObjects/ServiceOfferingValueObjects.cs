using BeninConnect.Modules.Services.Domain.Enums;

namespace BeninConnect.Modules.Services.Domain.ValueObjects;

public sealed record OfferingDetails(
    Guid CategoryId, string Title, string? Description, PriceType PriceType, decimal? PriceAmount, int? DurationMinutes, IReadOnlyList<string> Images,
    bool IsActive);
