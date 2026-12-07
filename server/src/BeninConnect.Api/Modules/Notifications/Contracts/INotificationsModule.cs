namespace BeninConnect.Modules.Notifications.Contracts;

public interface INotificationsModule
{
    Task<IReadOnlyList<MemberDevice>> GetDevicesAsync(Guid userId, CancellationToken ct);
}
