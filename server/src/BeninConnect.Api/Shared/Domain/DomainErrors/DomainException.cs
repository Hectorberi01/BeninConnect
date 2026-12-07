namespace BeninConnect.Shared.Domain.DomainErrors;

/// <summary>Règle métier violée : message lisible renvoyé tel quel au client (HTTP 400/409).</summary>
public class DomainException(string message) : Exception(message);
