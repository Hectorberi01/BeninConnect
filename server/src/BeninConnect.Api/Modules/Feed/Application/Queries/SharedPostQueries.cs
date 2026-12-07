using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Feed.Application;

/// <summary>null : introuvable ou non publique.</summary>
public sealed record GetSharedPostQuery(Guid Id) : IQuery<SharedPostDto?>;
