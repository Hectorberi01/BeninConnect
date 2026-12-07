namespace BeninConnect.Modules.Identity.Infrastructure.Tasks;

/// <summary>Section « Identity:OrphanData ».</summary>
public sealed class OrphanMemberDataSettings
{
    public const string Section = "Identity:OrphanData";

    /// <summary>false : rapport seulement, rien n'est effacé.</summary>
    public bool Purge { get; set; } = true;

    public int MaxPerRun { get; set; } = 100;

    /// <summary>Au-delà, rien n'est effacé : anomalie à vérifier (mauvaise base, table vidée…).</summary>
    public int AbortAbove { get; set; } = 500;
}
