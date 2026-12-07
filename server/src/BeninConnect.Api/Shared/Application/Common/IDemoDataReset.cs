namespace BeninConnect.Shared.Application;

/// <summary>Réinitialisation du jeu de démonstration (développement uniquement, implémentée par l'hôte).</summary>
public interface IDemoDataReset
{
    Task ResetAsync(CancellationToken ct);
}
