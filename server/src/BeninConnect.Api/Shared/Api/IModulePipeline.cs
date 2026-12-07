using Microsoft.AspNetCore.Routing;

namespace BeninConnect.Shared.Api;

/// <summary>
/// Module qui ajoute un middleware au pipeline HTTP (avant l'authentification).
/// </summary>
public interface IModulePipeline
{
    void UsePipeline(WebApplication app);
}
