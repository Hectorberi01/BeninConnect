using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Communities.Application;

public sealed record DeleteCommunityCommand(Guid Id) : ICommand<bool>;
