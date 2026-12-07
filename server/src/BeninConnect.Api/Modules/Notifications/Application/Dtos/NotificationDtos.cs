using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Modules.Notifications.Domain.Notifications;

namespace BeninConnect.Modules.Notifications.Application.Dtos;

public sealed record NotificationDto(
    Guid Id, Guid UserId, NotificationCategory Category, string Title, string Body, DateTimeOffset CreatedAt,
    bool IsRead, NotificationTarget Target, Guid? TargetId);
