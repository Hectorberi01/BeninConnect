namespace BeninConnect.Modules.Identity.Infrastructure.Tasks;

/// <summary>Section « Identity:Cleanup ».</summary>
public sealed class AccountCleanupSettings
{
    public const string Section = "Identity:Cleanup";

    /// <summary>Compte jamais vérifié supprimé après ce délai (0 : jamais).</summary>
    public int UnverifiedAccountDays { get; set; } = 30;
}
