using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Feed.Application;

public sealed record HidePostCommand(Guid Id, string? Reason) : ICommand<AdminPostDto>;

public sealed record UnhidePostCommand(Guid Id) : ICommand<AdminPostDto>;

public sealed record DeletePostCommand(Guid Id) : ICommand<bool>;

public sealed record DeleteCommentCommand(Guid Id) : ICommand<bool>;
