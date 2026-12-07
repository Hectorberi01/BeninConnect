namespace BeninConnect.Modules.Media.Infrastructure;

/// <summary>Section « Media:OrphanCleanup ».</summary>
public sealed class OrphanCleanupSettings
{
    public const string Section = "Media:OrphanCleanup";

    /// <summary>false (défaut) : rapport seulement, aucun fichier effacé.</summary>
    public bool Delete { get; set; }

    /// <summary>Fichiers récents ignorés (envoyés mais pas encore enregistrés dans une publication).</summary>
    public int GraceDays { get; set; } = 7;

    public int MaxDeletesPerRun { get; set; } = 500;
}
