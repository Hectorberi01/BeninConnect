using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace BeninConnect.Shared.Infrastructure.Dtos;

/// <summary>Base de données d'un module, migrée au démarrage (dans l'ordre d'enregistrement).</summary>
public sealed record ModuleDatabase(string Module, Type ContextType);
