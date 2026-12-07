using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Contracts.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Commands;

public sealed record HidePostCommand(Guid Id, string? Reason) : ICommand<AdminPostDto>;

public sealed record UnhidePostCommand(Guid Id) : ICommand<AdminPostDto>;

public sealed record DeletePostCommand(Guid Id) : ICommand<bool>;

public sealed record DeleteCommentCommand(Guid Id) : ICommand<bool>;
