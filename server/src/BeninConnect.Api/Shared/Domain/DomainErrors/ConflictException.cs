namespace BeninConnect.Shared.Domain;

/// <summary>Conflit d'unicité ou d'état (HTTP 409).</summary>
public sealed class ConflictException(string message) : DomainException(message);
