using BeninConnect.Modules.Communities.Domain;

namespace BeninConnect.Modules.Communities.Application;

public sealed record AdminCommunityDto(
    Guid Id, string Name, string Category, string City, string Country, CommunityVisibility Visibility, string OwnerName,
    int MemberCount, int PostCount, int PendingRequests, DateTimeOffset CreatedAt);
