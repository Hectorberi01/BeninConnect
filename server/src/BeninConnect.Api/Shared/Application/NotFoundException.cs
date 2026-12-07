namespace BeninConnect.Shared.Application;

/// <summary>Ressource absente ou invisible pour l'utilisateur courant (HTTP 404).</summary>
public sealed class NotFoundException(string resource) : Exception($"{resource} introuvable.");
