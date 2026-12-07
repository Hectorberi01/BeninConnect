using BeninConnect.BackgroundJobs.Scheduling;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.BackgroundJobs.Scheduling.Dtos;

namespace BeninConnect.BackgroundJobs.Jobs;

public sealed class OrphanMemberDataJob : IBackgroundJob
{
    public string Key => IdentityTasks.OrphanMemberData;
    public string Name => "Données de comptes supprimés";
    public string Module => "Identité";
    public string Description => "Efface les données restées dans les modules après une suppression de compte incomplète (MemberDeleted relancé). Au plus 100 comptes par passage ; arrêt sans rien effacer au-delà de 500 (Identity:OrphanData).";
    public JobSchedule Schedule { get; } = JobSchedule.DailyAt(new TimeOnly(3, 50));
}
