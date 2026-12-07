using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Communities.Contracts.Dtos;

public sealed record CommunityInfo(Guid Id, string Name, Guid OwnerId, bool IsPrivate = false);

/// <summary>Adhésion d'un membre (console). Role : Member, Moderator, Owner.</summary>
public sealed record MemberCommunity(Guid Id, string Name, string Role, bool IsPrivate, DateTimeOffset JoinedAt);

public sealed record CommunityStats(int Total, int Private, IReadOnlyList<LabelCount> TopByMembers);

public sealed record CommunityExportRow(
    Guid Id, string Name, string Category, string Country, string City, string Visibility, int Members, DateTimeOffset CreatedAt);
