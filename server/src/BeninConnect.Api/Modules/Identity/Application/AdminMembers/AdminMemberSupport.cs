using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Modules.Moderation.Contracts;
using BeninConnect.Modules.Identity.Application.Dtos;

namespace BeninConnect.Modules.Identity.Application.AdminMembers;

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
            u.Id, 
            u.FirstName, 
            u.LastName, 
            u.Email, 
            u.Country, 
            u.City, 
            u.AvatarColor, 
            u.AvatarImage, 
            u.JoinedAt,
            u.IsEmailVerified,
            u.IsSuspended, 
            u.SuspensionReason, 
            posts.GetValueOrDefault(u.Id),
            comments.GetValueOrDefault(u.Id),
            reports.GetValueOrDefault(u.Id)))
            .ToList();
    }
}
