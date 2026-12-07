using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Events.Contracts;
using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Messaging.Contracts;
using BeninConnect.Modules.Moderation.Contracts;
using BeninConnect.Modules.Notifications.Contracts;
using BeninConnect.Modules.Identity.Application.Dtos;

namespace BeninConnect.Modules.Identity.Application.AdminMembers;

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
