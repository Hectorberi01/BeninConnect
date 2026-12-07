using System.Security.Cryptography;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Commands;

public sealed record RequestBookingCommand(Guid TripId, decimal WeightKg, ParcelCategory Category, string Description, bool Certified) : ICommand<BookingDto>;

public sealed record AcceptBookingCommand(Guid Id) : ICommand<BookingDto>;

public sealed record DeclineBookingCommand(Guid Id, string? Reason) : ICommand<BookingDto>;

public sealed record CancelBookingCommand(Guid Id) : ICommand<BookingDto>;

public sealed record IssueDeliveryCodeCommand(Guid Id) : ICommand<DeliveryCodeDto>;

public sealed record DeliverBookingCommand(Guid Id, string Code) : ICommand<BookingDto>;

public sealed record DisputeBookingCommand(Guid Id, string Reason) : ICommand<BookingDto>;

public sealed record ReviewBookingCommand(Guid Id, int Rating, string? Comment) : ICommand<VoyageReviewDto>;

public sealed record ReportVoyageCommand(VoyageReportTarget TargetType, Guid TargetId, string Reason) : ICommand<CountDto>;
