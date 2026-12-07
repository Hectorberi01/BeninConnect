using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Notifications.Application;

public static class NotificationMapping
{
    public static NotificationDto ToDto(this Notification n) =>
        new(n.Id, n.UserId, n.Category, n.Title, n.Body, n.CreatedAt, n.IsRead, n.Target, n.TargetId);
}
