namespace BeninConnect.Shared.Domain;

/// <summary>Règle métier violée : message lisible renvoyé tel quel au client (HTTP 400/409).</summary>
public class DomainException(string message) : Exception(message);

/// <summary>Règle métier : cet acteur n'a pas le droit de faire cette action sur l'agrégat (HTTP 403).</summary>
public sealed class ActionNotAllowedException(string message) : DomainException(message);

/// <summary>Conflit d'unicité ou d'état (HTTP 409).</summary>
public sealed class ConflictException(string message) : DomainException(message);
