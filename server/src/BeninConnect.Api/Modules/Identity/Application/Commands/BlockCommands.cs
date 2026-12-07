using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Application;

public sealed record BlockUserCommand(Guid UserId) : ICommand<bool>;

public sealed record UnblockUserCommand(Guid UserId) : ICommand<bool>;
