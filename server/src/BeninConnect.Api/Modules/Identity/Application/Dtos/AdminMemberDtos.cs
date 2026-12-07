using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Events.Contracts;
using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Messaging.Contracts;
using BeninConnect.Modules.Moderation.Contracts;
using BeninConnect.Modules.Notifications.Contracts;
using BeninConnect.Modules.Communities.Contracts.Dtos;
using BeninConnect.Modules.Events.Contracts.Dtos;
using BeninConnect.Modules.Feed.Contracts.Dtos;
using BeninConnect.Modules.Messaging.Contracts.Dtos;
using BeninConnect.Modules.Moderation.Contracts.Dtos;
using BeninConnect.Modules.Notifications.Contracts.Dtos;

namespace BeninConnect.Modules.Identity.Application.Dtos;

public sealed record AdminMemberDto(
    Guid Id, string FirstName, string LastName, string Email, string Country, string City, string AvatarColor, string? AvatarImage,
    DateTimeOffset JoinedAt, bool IsEmailVerified, bool IsSuspended, string? SuspensionReason, int PostCount, int CommentCount, int ReportCount);

/// <summary>Signalement visant le membre, avec le nom de son auteur.</summary>
public sealed record AdminMemberReportDto(Guid Id, string ReporterName, string Reason, string Status, string Details, DateTimeOffset CreatedAt);

/// <summary>Fiche complète d'un membre pour la console (profil, activité, modération, appareils).</summary>
public sealed record AdminMemberDetailDto(
    AdminMemberDto Member, string Profession, string Bio, IReadOnlyList<string> Communities, IReadOnlyList<AdminPostDto> RecentPosts,
    string OriginCity = "", IReadOnlyList<string>? Interests = null, string? CoverImage = null, DateTimeOffset? SuspendedAt = null,
    IReadOnlyList<MemberCommunity>? Memberships = null, IReadOnlyList<MemberEvent>? Events = null, MemberMessagingStats? Messaging = null,
    IReadOnlyList<AdminMemberReportDto>? ReportsAbout = null, int ReportsFiled = 0, int BlockedCount = 0, int BlockedByCount = 0,
    IReadOnlyList<MemberDevice>? Devices = null);

/// <summary>Activité d'un membre dans les autres modules (fiche admin).</summary>
public sealed record MemberActivity(
    IReadOnlyList<MemberCommunity> Memberships, IReadOnlyList<AdminPostDto> RecentPosts, IReadOnlyList<MemberEvent> Events,
    MemberMessagingStats Messaging, IReadOnlyList<MemberReport> ReportsAbout, int ReportsFiled, IReadOnlyList<MemberDevice> Devices);
