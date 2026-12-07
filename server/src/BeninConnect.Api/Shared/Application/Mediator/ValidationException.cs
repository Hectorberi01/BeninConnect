using System.Reflection;

namespace BeninConnect.Shared.Application.Mediator;

/// <summary>Erreurs de validation par champ (HTTP 400, ValidationProblemDetails).</summary>
public sealed class ValidationException(IDictionary<string, string[]> errors)
    : Exception("Les données envoyées sont invalides.")
{
    public IDictionary<string, string[]> Errors { get; } = errors;
}
