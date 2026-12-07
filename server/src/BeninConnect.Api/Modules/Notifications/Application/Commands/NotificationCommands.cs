using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Notifications.Application.Dtos;
using BeninConnect.Modules.Notifications.Domain.Notifications;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Notifications.Application.Commands;

public sealed record MarkNotificationReadCommand(Guid Id) : ICommand<NotificationDto>;

public sealed record MarkAllNotificationsReadCommand : ICommand<CountDto>;

/// <summary>Supprime une de mes notifications.</summary>
public sealed record DeleteNotificationCommand(Guid Id) : ICommand<CountDto>;

/// <summary>Supprime toutes mes notifications (ou celles d'une catégorie).</summary>
public sealed record ClearNotificationsCommand(NotificationCategory? Category) : ICommand<CountDto>;
