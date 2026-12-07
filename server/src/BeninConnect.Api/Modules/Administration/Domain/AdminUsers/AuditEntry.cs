namespace BeninConnect.Modules.Administration.Domain.AdminUsers;

/// <summary>Trace d'une action d'administration (qui, quoi, sur quoi, quand).</summary>
public sealed class AuditEntry
{
    private AuditEntry()
    {
    }

    public Guid Id { get; private set; }
    public Guid AdminId { get; private set; }
    public string AdminName { get; private set; } = string.Empty;
    public string Action { get; private set; } = string.Empty;
    public string TargetType { get; private set; } = string.Empty;
    public Guid? TargetId { get; private set; }
    public string Details { get; private set; } = string.Empty;
    public DateTimeOffset At { get; private set; }

    public static AuditEntry Create(AdminUser admin, string action, string targetType, Guid? targetId, string details, DateTimeOffset now) => new()
    {
        Id = Guid.NewGuid(),
        AdminId = admin.Id,
        AdminName = admin.DisplayName,
        Action = action,
        TargetType = targetType,
        TargetId = targetId,
        Details = details.Length > 500 ? details[..500] : details,
        At = now
    };
}
