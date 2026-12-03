namespace BeninConnect.Shared.Application;

/// <summary>Panne technique côté serveur (outil absent, stockage, fichier corrompu) : HTTP 503, message lisible pour la console.</summary>
public sealed class InfrastructureException(string message, Exception? inner = null) : Exception(message, inner);
