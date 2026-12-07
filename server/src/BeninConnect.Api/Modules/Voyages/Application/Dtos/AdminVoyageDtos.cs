using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Voyages.Application.Dtos;

public sealed record VoyagesOverviewDto(
    int OpenTrips, int UpcomingTrips, int PendingBookings, int AcceptedBookings, int DeliveredBookings, int Disputes, int OpenReports, int HiddenTrips,
    int DeliveredLast30Days, IReadOnlyList<LabelCount> TopRoutes);

/// <summary>Console : le nom complet du membre est visible de l'équipe (jamais l'email ni le téléphone).</summary>
public sealed record AdminTripDto(
    Guid Id, Guid TravelerId, string TravelerName, string FromCountry, string FromCity, string ToCountry, string ToCity, DateOnly DepartureDate,
    decimal CapacityKg, decimal ReservedKg, TripStatus Status, TripHiddenReason HiddenReason, string? HiddenNote, int ReportCount, int BookingCount,
    DateTimeOffset CreatedAt);

public sealed record AdminBookingDto(
    Guid Id, Guid TripId, string Route, DateOnly DepartureDate, Guid SenderId, string SenderName, Guid TravelerId, string TravelerName, decimal WeightKg,
    ParcelCategory Category, string Description, BookingStatus Status, BookingStatus? StatusBeforeDispute, string? DisputeReason, Guid? DisputedBy,
    DateTimeOffset? DisputedAt, string? ResolutionNote, int DeliveryAttempts, DateTimeOffset CreatedAt, DateTimeOffset? DeliveredAt);

public sealed record AdminVoyageReportDto(
    Guid Id, VoyageReportTarget TargetType, Guid TargetId, string TargetLabel, Guid? TripId, Guid AuthorId, string AuthorName, string Reason,
    DateTimeOffset CreatedAt, bool Handled, string? Decision);

public sealed record AdminVoyageReviewDto(
    Guid Id, Guid BookingId, string AuthorName, string TargetName, bool AboutTraveler, int Rating, string? Comment, bool IsHidden, string? HiddenReason,
    int ReportCount, DateTimeOffset CreatedAt);

public sealed record AdminTripDetailDto(
    AdminTripDto Trip, IReadOnlyList<ParcelCategory> AcceptedCategories, decimal? PricePerKg, string Currency, string? DropOffZones, string? Notes,
    IReadOnlyList<AdminBookingDto> Bookings, IReadOnlyList<AdminVoyageReportDto> Reports, IReadOnlyList<AdminVoyageReviewDto> Reviews);

public sealed record VoyagesSettingsDto(bool Enabled, DateTimeOffset? UpdatedAt, string? UpdatedBy);
