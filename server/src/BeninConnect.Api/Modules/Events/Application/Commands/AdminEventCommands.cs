using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Events.Application;

public sealed record DeleteEventCommand(Guid Id) : ICommand<bool>;
