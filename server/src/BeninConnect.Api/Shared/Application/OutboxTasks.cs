namespace BeninConnect.Shared.Application;

/// <summary>Clé de la tâche de reprise des événements d'intégration (planifiée dans BackgroundJobs).</summary>
public static class OutboxTasks
{
    public const string Dispatch = "outbox.dispatch";
}
