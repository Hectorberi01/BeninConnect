using System.Security.Cryptography;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed record GetMyBookingsQuery : IQuery<IReadOnlyList<BookingDto>>;

public sealed record GetBookingQuery(Guid Id) : IQuery<BookingDto>;
