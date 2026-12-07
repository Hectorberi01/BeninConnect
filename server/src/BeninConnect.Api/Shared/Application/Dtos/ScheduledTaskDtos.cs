namespace BeninConnect.Shared.Application;

/// <summary>Manual : lancée depuis la console (une tâche peut alors ignorer sa condition d'horaire).</summary>
public sealed record ScheduledTaskRun(bool Manual);
