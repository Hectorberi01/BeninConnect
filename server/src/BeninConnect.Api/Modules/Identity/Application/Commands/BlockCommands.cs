using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Commands;

public sealed record BlockUserCommand(Guid UserId) : ICommand<bool>;

public sealed record UnblockUserCommand(Guid UserId) : ICommand<bool>;
