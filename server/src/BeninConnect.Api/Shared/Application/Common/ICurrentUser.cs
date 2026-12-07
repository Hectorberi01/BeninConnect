namespace BeninConnect.Shared.Application.Common;

/// <summary>Membre authentifié de la requête HTTP courante.</summary>
public interface ICurrentUser
{
    bool IsAuthenticated { get; }

    /// <summary>Identifiant du membre ; exception si la requête est anonyme.</summary>
    Guid Id { get; }
}
