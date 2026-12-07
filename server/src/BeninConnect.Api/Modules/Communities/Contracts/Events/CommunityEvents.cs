using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Communities.Contracts;

public sealed record CommunityJoined(Guid CommunityId, string CommunityName, Guid UserId) : IIntegrationEvent;

/// <summary>Les publications et événements rattachés deviennent hors communauté.</summary>
public sealed record CommunityDeleted(Guid CommunityId) : IIntegrationEvent;
