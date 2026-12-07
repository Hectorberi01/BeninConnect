using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Notifications.Application.Dtos;
using BeninConnect.Modules.Notifications.Domain.Notifications;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Notifications.Application.Notifications;

public static class NotificationMapping
{
    public static NotificationDto ToDto(this Notification n) =>
        new(n.Id, n.UserId, n.Category, n.Title, n.Body, n.CreatedAt, n.IsRead, n.Target, n.TargetId);
}
