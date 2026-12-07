using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Application.Queries;

/// <summary>null : introuvable ou non publique.</summary>
public sealed record GetSharedPostQuery(Guid Id) : IQuery<SharedPostDto?>;
