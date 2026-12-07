namespace BeninConnect.Modules.Identity.Contracts;

/// <summary>Clés des tâches de fond du module (planifiées par BackgroundJobs).</summary>
public static class IdentityTasks
{
    public const string AccountsCleanup = "identity.accounts-cleanup";
    public const string OrphanMemberData = "identity.orphan-member-data";
}
