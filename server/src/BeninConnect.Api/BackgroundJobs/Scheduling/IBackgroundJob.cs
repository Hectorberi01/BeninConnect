using BeninConnect.BackgroundJobs.Scheduling.Dtos;

namespace BeninConnect.BackgroundJobs.Scheduling;

/// <summary>
/// Définition d'une tâche planifiée (un fichier par tâche dans Jobs/). Key est la clé de l'IScheduledTask
/// enregistrée par le module concerné : la logique reste dans le module, l'horaire est décidé ici.
/// </summary>
public interface IBackgroundJob
{
    string Key { get; }

    string Name { get; }

    /// <summary>Module qui exécute la tâche (affiché dans la console).</summary>
    string Module { get; }

    string Description { get; }

    JobSchedule Schedule { get; }
}
