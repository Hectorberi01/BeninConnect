namespace BeninConnect.Modules.Services.Domain;

public sealed record OfferingDetails(
    Guid CategoryId, string Title, string? Description, PriceType PriceType, decimal? PriceAmount, int? DurationMinutes, IReadOnlyList<string> Images,
    bool IsActive);
