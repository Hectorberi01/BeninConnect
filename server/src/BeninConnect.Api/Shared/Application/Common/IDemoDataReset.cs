namespace BeninConnect.Shared.Application.Common;

/// <summary>Réinitialisation du jeu de démonstration (développement uniquement, implémentée par l'hôte).</summary>
public interface IDemoDataReset
{
    Task ResetAsync(CancellationToken ct);
}
