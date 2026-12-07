using System.Reflection;

namespace BeninConnect.Shared.Application.Mediator;

/// <summary>Requête dotée de règles de validation, vérifiées avant le handler.</summary>
public interface IValidatable
{
    IEnumerable<(string Field, string Error)> Validate();
}
