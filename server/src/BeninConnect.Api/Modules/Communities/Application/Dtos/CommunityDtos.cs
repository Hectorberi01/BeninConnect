using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Communities.Domain.Communities;
using BeninConnect.Modules.Identity.Contracts.Dtos;

namespace BeninConnect.Modules.Communities.Application.Dtos;

public sealed record CommunityDto(
    Guid Id, string Name, string Description, string Category, string Country, string City,
    CommunityVisibility Visibility, string? CoverImage, Guid OwnerId, IReadOnlyList<Guid> ModeratorIds,
    DateTimeOffset CreatedAt, IReadOnlyList<Guid> MemberIds);

public sealed record CommunityMemberDto(UserDto User, CommunityRole Role);

public sealed record MembershipDto(MembershipStatus Status);
