using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Modules.Identity.Contracts.Dtos;

public sealed record UserDto(
    Guid Id, string FirstName, string LastName, string Email, string Profession, string Country, string City,
    string OriginCity, string Bio, IReadOnlyList<string> Interests, string AvatarColor, string? CoverImage,
    DateTimeOffset JoinedAt, bool IsEmailVerified, string? AvatarImage, bool IsOfficial = false);

public sealed record MemberStats(int Total, int Verified, int Suspended, IReadOnlyList<DateTimeOffset> JoinedSince, IReadOnlyList<LabelCount> TopCountries);

public sealed record MemberExportRow(
    Guid Id, string FirstName, string LastName, string Email, string Country, string City, DateTimeOffset JoinedAt, bool IsEmailVerified, bool IsSuspended);

public sealed record PrivacySettingsDto(bool PrivateProfile, bool ShowCity, bool AllowMessages);
