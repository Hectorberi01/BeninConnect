using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application.Commands;

public sealed record DeleteCommunityCommand(Guid Id) : ICommand<bool>;
