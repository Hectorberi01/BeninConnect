namespace BeninConnect.Shared.Domain;

/// <summary>Règle métier : cet acteur n'a pas le droit de faire cette action sur l'agrégat (HTTP 403).</summary>
public sealed class ActionNotAllowedException(string message) : DomainException(message);
