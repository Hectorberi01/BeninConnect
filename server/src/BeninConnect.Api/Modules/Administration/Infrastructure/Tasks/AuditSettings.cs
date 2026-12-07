namespace BeninConnect.Modules.Administration.Infrastructure.Tasks;

/// <summary>Section « Audit ».</summary>
public sealed class AuditSettings
{
    public const string Section = "Audit";

    /// <summary>0 : conservation illimitée.</summary>
    public int RetentionMonths { get; set; } = 12;
}
