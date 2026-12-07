using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Commands;

public sealed record CreateServiceRequestCommand(Guid OfferingId, string Message, DateOnly? PreferredDate, string? City) : ICommand<RequestDto>;

public sealed record AcceptServiceRequestCommand(Guid Id) : ICommand<RequestDto>;

public sealed record DeclineServiceRequestCommand(Guid Id, string? Reason) : ICommand<RequestDto>;

public sealed record CompleteServiceRequestCommand(Guid Id) : ICommand<RequestDto>;

public sealed record CancelServiceRequestCommand(Guid Id) : ICommand<RequestDto>;

public sealed record CreateReviewCommand(Guid RequestId, int Rating, string? Comment) : ICommand<ReviewDto>;

public sealed record EditReviewCommand(Guid Id, int Rating, string? Comment) : ICommand<ReviewDto>;

public sealed record ReplyReviewCommand(Guid Id, string Reply) : ICommand<ReviewDto>;

public sealed record ReportServiceCommand(ReportTarget TargetType, Guid TargetId, string Reason) : ICommand<CountDto>;
