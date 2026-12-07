using System.Security.Cryptography;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Queries;

public sealed record GetMyBookingsQuery : IQuery<IReadOnlyList<BookingDto>>;

public sealed record GetBookingQuery(Guid Id) : IQuery<BookingDto>;
