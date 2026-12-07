using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.Commands;

public sealed record DeleteEventCommand(Guid Id) : ICommand<bool>;
