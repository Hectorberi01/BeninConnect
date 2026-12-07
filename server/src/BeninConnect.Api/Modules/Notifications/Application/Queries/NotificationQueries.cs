using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Notifications.Application.Dtos;
using BeninConnect.Modules.Notifications.Domain.Notifications;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Notifications.Application.Queries;

public sealed record GetNotificationsQuery(NotificationCategory? Category) : IQuery<IReadOnlyList<NotificationDto>>;

public sealed record GetUnreadNotificationCountQuery : IQuery<CountDto>;
