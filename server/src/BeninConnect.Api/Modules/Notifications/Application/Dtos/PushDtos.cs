using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Modules.Notifications.Domain.Notifications;

namespace BeninConnect.Modules.Notifications.Application.Dtos;

/// <summary>Notification à pousser vers les téléphones du membre (traitée en arrière-plan).</summary>
public sealed record PushRequest(Guid NotificationId, Guid UserId, NotificationCategory Category, string Title, string Body, NotificationTarget Target, Guid? TargetId);

/// <summary>Message prêt à partir vers un téléphone.</summary>
public sealed record PushMessage(string Token, string Title, string Body, int Badge, IReadOnlyDictionary<string, string?> Data);
