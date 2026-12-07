namespace BeninConnect.Modules.Jobs.Domain.Enums;

/// <summary>Ordre = priorité d'affichage entre doublons (France Travail d'abord).</summary>
public enum JobSource
{
    FranceTravail,
    ReliefWeb,
    Adzuna,
    Remotive
}
