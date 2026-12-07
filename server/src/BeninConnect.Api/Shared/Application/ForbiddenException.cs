namespace BeninConnect.Shared.Application;

/// <summary>Accès refusé par un contrôle de la couche Application (HTTP 403).</summary>
public sealed class ForbiddenException(string message) : Exception(message);
