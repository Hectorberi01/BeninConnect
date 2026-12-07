using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Communities.Application;

/// <summary>null : introuvable.</summary>
public sealed record GetSharedCommunityQuery(Guid Id) : IQuery<SharedCommunityDto?>;
