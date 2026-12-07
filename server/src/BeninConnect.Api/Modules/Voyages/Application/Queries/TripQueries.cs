using System.Text;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Trips;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Queries;

public sealed record SearchTripsQuery(
    string? From, string? To, string? FromCity, string? ToCity, DateOnly? After, DateOnly? Before, ParcelCategory? Category, decimal? MinKg,
    string? Cursor, int Take = 20) : IQuery<TripPageDto>;

public sealed record GetTripQuery(Guid Id) : IQuery<TripDetailDto>;

public sealed record GetMyTripsQuery : IQuery<IReadOnlyList<MyTripDto>>;

public sealed record GetVoyagesInfoQuery : IQuery<VoyagesInfoDto>;

public sealed record GetVoyageStatsQuery(Guid UserId) : IQuery<VoyageStatsDto>;

public sealed record GetVoyageReviewsQuery(Guid UserId) : IQuery<VoyageReviewPageDto>;
