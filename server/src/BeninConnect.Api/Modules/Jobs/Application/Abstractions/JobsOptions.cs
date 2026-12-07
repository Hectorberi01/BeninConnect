using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Modules.Jobs.Domain.Enums;

namespace BeninConnect.Modules.Jobs.Application.Abstractions;

/// <summary>Section « Jobs » : réglages techniques. Sources, recherches et secrets se règlent dans la console.</summary>
public sealed class JobsOptions
{
    public const string Section = "Jobs";

    /// <summary>Imports automatiques (faux en revue Apple / Google et dans les tests).</summary>
    public bool WorkerEnabled { get; set; } = true;

    public int FirstImportDays { get; set; } = 31;
    public int NextImportDays { get; set; } = 3;
    public int RecheckAfterDays { get; set; } = 3;
    public int RechecksPerRun { get; set; } = 50;

    /// <summary>Source qui ne permet pas de vérifier une offre : expirée si absente des imports depuis ce délai.</summary>
    public int UnverifiableExpireAfterDays { get; set; } = 30;

    public int PurgeAfterDays { get; set; } = 90;
    public int RequestDelayMs { get; set; } = 300;
    public int MaxRetries { get; set; } = 3;

    /// <summary>Secrets passés par l'environnement : prioritaires sur ceux de la console.</summary>
    public SecretOverride FranceTravail { get; set; } = new();

    public SecretOverride Adzuna { get; set; } = new();

    public string? EnvironmentSecret(JobSource source) => source switch
    {
        JobSource.FranceTravail => FranceTravail.ClientSecret,
        JobSource.Adzuna => Adzuna.AppKey,
        _ => null
    } is { Length: > 0 } s ? s : null;
}
