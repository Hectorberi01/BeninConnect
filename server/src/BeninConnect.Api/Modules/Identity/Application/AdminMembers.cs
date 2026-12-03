using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Events.Contracts;
using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Modules.Messaging.Contracts;
using BeninConnect.Modules.Moderation.Contracts;
using BeninConnect.Modules.Notifications.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Identity.Application;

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

/// <summary>Status : all, active, suspended, unverified.</summary>
public sealed record GetAdminMembersQuery(string? Search, string? Status, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminMemberDto>>;

public sealed record GetAdminMemberQuery(Guid Id) : IQuery<AdminMemberDetailDto>;

public sealed record SuspendMemberCommand(Guid Id, string Reason) : ICommand<AdminMemberDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() => Rules.Length(nameof(Reason), Reason, "Le motif", 5, 300);
}

public sealed record ReactivateMemberCommand(Guid Id) : ICommand<AdminMemberDto>;

public sealed class GetAdminMembersHandler(IIdentityDb db, AdminMemberSupport support) : IRequestHandler<GetAdminMembersQuery, PagedResult<AdminMemberDto>>
{
    public async Task<PagedResult<AdminMemberDto>> Handle(GetAdminMembersQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var users = db.Users.AsNoTracking();
        if (Text.Like(request.Search) is { } q)
        {
            users = users.Where(u => (u.FirstName + " " + u.LastName).ToLower().Contains(q) || u.Email.Contains(q) || u.City.ToLower().Contains(q));
        }

        users = request.Status switch
        {
            "active" => users.Where(u => !u.IsSuspended && u.IsEmailVerified),
            "suspended" => users.Where(u => u.IsSuspended),
            "unverified" => users.Where(u => !u.IsEmailVerified),
            _ => users
        };

        var total = await users.CountAsync(ct);
        var page = await users.OrderByDescending(u => u.JoinedAt).Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminMemberDto>(await support.DescribeAsync(page, ct), total, skip);
    }
}

public sealed class GetAdminMemberHandler(IIdentityDb db, MemberActivityReader activityReader, AdminMemberSupport support) : IRequestHandler<GetAdminMemberQuery, AdminMemberDetailDto>
{
    public async Task<AdminMemberDetailDto> Handle(GetAdminMemberQuery request, CancellationToken ct)
    {
        var user = await db.Users.AsNoTracking().FirstOrDefaultAsync(u => u.Id == request.Id, ct) ?? throw new NotFoundException("Membre");
        var member = (await support.DescribeAsync([user], ct))[0];
        var activity = await activityReader.ReadAsync(user.Id, ct);
        var reporterIds = activity.ReportsAbout.Select(r => r.ReporterId).Distinct().ToList();
        var reporters = await db.Users.AsNoTracking().Where(u => reporterIds.Contains(u.Id))
            .ToDictionaryAsync(u => u.Id, u => u.FirstName + " " + u.LastName, ct);

        return new AdminMemberDetailDto(
            member, user.Profession, user.Bio, activity.Memberships.Select(m => m.Name).ToList(), activity.RecentPosts,
            user.OriginCity, user.Interests.ToList(), user.CoverImage, user.SuspendedAt,
            activity.Memberships,
            activity.Events,
            activity.Messaging,
            activity.ReportsAbout.Select(r => new AdminMemberReportDto(r.Id, reporters.GetValueOrDefault(r.ReporterId, "Compte supprimé"), r.Reason, r.Status, r.Details, r.CreatedAt)).ToList(),
            activity.ReportsFiled,
            await db.Blocks.CountAsync(b => b.BlockerId == user.Id, ct),
            await db.Blocks.CountAsync(b => b.BlockedId == user.Id, ct),
            activity.Devices);
    }
}

/// <summary>Activité d'un membre dans les autres modules (fiche admin).</summary>
public sealed record MemberActivity(
    IReadOnlyList<MemberCommunity> Memberships, IReadOnlyList<AdminPostDto> RecentPosts, IReadOnlyList<MemberEvent> Events,
    MemberMessagingStats Messaging, IReadOnlyList<MemberReport> ReportsAbout, int ReportsFiled, IReadOnlyList<MemberDevice> Devices);

/// <summary>Lit l'activité d'un membre par les contrats des autres modules.</summary>
public sealed class MemberActivityReader(
    IFeedModeration feedModeration, IModerationModule moderation, ICommunityDirectory communityDirectory, IEventsModule events, IMessagingModule messaging, INotificationsModule notifications)
{
    public async Task<MemberActivity> ReadAsync(Guid userId, CancellationToken ct) => new(
        await communityDirectory.GetMembershipsAsync(userId, ct),
        await feedModeration.GetRecentPostsForAdminAsync(userId, 10, ct),
        await events.GetMemberEventsAsync(userId, 20, ct),
        await messaging.GetMemberStatsAsync(userId, ct),
        await moderation.GetReportsAboutMemberAsync(userId, 20, ct),
        await moderation.CountReportsFiledByAsync(userId, ct),
        await notifications.GetDevicesAsync(userId, ct));
}

public sealed class SuspendMemberHandler(IIdentityDb db, IAdminSession admin, TimeProvider clock, AdminMemberSupport support) : IRequestHandler<SuspendMemberCommand, AdminMemberDto>
{
    public async Task<AdminMemberDto> Handle(SuspendMemberCommand request, CancellationToken ct)
    {
        var user = await db.Users.FirstOrDefaultAsync(u => u.Id == request.Id, ct) ?? throw new NotFoundException("Membre");
        user.Suspend(request.Reason, clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Membre suspendu", "User", user.Id, $"{user.DisplayName} : {request.Reason.Trim()}", ct);
        return (await support.DescribeAsync([user], ct))[0];
    }
}

public sealed class ReactivateMemberHandler(IIdentityDb db, IAdminSession admin, AdminMemberSupport support) : IRequestHandler<ReactivateMemberCommand, AdminMemberDto>
{
    public async Task<AdminMemberDto> Handle(ReactivateMemberCommand request, CancellationToken ct)
    {
        var user = await db.Users.FirstOrDefaultAsync(u => u.Id == request.Id, ct) ?? throw new NotFoundException("Membre");
        user.Reactivate();
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Membre réactivé", "User", user.Id, user.DisplayName, ct);
        return (await support.DescribeAsync([user], ct))[0];
    }
}

/// <summary>Console : membres ; compteurs fournis par Feed et Moderation via leurs contrats. Outils communs à ses handlers.</summary>
public sealed class AdminMemberSupport(IFeedStatistics feedStatistics, IModerationModule moderation)
{
    public async Task<List<AdminMemberDto>> DescribeAsync(IReadOnlyList<User> users, CancellationToken ct)
    {
        var ids = users.Select(u => u.Id).ToList();
        var posts = await feedStatistics.CountPostsByAuthorAsync(ids, ct);
        var comments = await feedStatistics.CountCommentsByAuthorAsync(ids, ct);
        var reports = await moderation.CountReportsAsync(ReportTarget.User, ids, ct);
        return users.Select(u => new AdminMemberDto(
            u.Id, u.FirstName, u.LastName, u.Email, u.Country, u.City, u.AvatarColor, u.AvatarImage, u.JoinedAt, u.IsEmailVerified,
            u.IsSuspended, u.SuspensionReason, posts.GetValueOrDefault(u.Id), comments.GetValueOrDefault(u.Id), reports.GetValueOrDefault(u.Id))).ToList();
    }
}
