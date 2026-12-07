namespace BeninConnect.Modules.Voyages.Domain.ValueObjects;

/// <summary>Résultat d'une saisie du code de remise. JustLocked : cet essai vient de bloquer le code.</summary>
public sealed record DeliveryAttempt(bool Delivered, bool JustLocked, int AttemptsLeft)
{
    /// <summary>Message à renvoyer au voyageur (null : livré).</summary>
    public string? Failure => Delivered ? null
        : JustLocked ? "Code erroné. Trop d'essais : l'expéditeur doit générer un nouveau code."
        : $"Code erroné. Il reste {AttemptsLeft} essai(s).";
}
