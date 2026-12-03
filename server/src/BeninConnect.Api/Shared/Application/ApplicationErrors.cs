namespace BeninConnect.Shared.Application;

/// <summary>Ressource absente ou invisible pour l'utilisateur courant (HTTP 404).</summary>
public sealed class NotFoundException(string resource) : Exception($"{resource} introuvable.");

/// <summary>Accès refusé par un contrôle de la couche Application (HTTP 403).</summary>
public sealed class ForbiddenException(string message) : Exception(message);
