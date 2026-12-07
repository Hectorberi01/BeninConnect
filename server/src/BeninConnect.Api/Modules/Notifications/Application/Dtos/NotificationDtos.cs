using BeninConnect.Modules.Notifications.Domain;

namespace BeninConnect.Modules.Notifications.Application;

public sealed record NotificationDto(
    Guid Id, Guid UserId, NotificationCategory Category, string Title, string Body, DateTimeOffset CreatedAt,
    bool IsRead, NotificationTarget Target, Guid? TargetId);
