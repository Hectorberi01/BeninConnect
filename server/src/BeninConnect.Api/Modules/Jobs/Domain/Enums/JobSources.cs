namespace BeninConnect.Modules.Jobs.Domain.Enums;

public static class JobSources
{
    public static string Label(JobSource source) => source switch
    {
        JobSource.FranceTravail => "France Travail",
        JobSource.ReliefWeb => "ReliefWeb",
        JobSource.Adzuna => "Adzuna",
        JobSource.Remotive => "Remotive",
        _ => source.ToString()
    };

    /// <summary>Intervalle minimal entre deux imports (quotas des API).</summary>
    public static int MinIntervalMinutes(JobSource source) => source switch
    {
        JobSource.FranceTravail => 30,
        JobSource.ReliefWeb => 60,
        _ => 360
    };

    public static int DefaultIntervalMinutes(JobSource source) => source == JobSource.FranceTravail ? 120 : 360;
}
