using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Modules.Voyages.Domain.Enums;

namespace BeninConnect.Modules.Voyages.Api.Requests;

public sealed record BookingBody(decimal WeightKg, ParcelCategory Category, string Description, bool Certified);

public sealed record DeliverBody(string Code);

public sealed record VoyageReviewBody(int Rating, string? Comment);

public sealed record VoyageReportBody(VoyageReportTarget TargetType, Guid TargetId, string Reason);

public sealed record RouteAlertBody(string FromCountry, string? FromCity, string ToCountry, string? ToCity, DateOnly? After, DateOnly? Before);

public sealed record ResolveBody(DisputeOutcome Outcome, string Note);

public sealed record VoyageVisibilityBody(string? Reason);

public sealed record VoyagesEnabledBody(bool Enabled);
