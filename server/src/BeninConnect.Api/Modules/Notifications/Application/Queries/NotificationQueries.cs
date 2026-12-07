using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Notifications.Application;

public sealed record GetNotificationsQuery(NotificationCategory? Category) : IQuery<IReadOnlyList<NotificationDto>>;

public sealed record GetUnreadNotificationCountQuery : IQuery<CountDto>;
