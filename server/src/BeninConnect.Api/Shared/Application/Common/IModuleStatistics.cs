using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Shared.Application.Common;

/// <summary>Volumétrie d'un module (page Système de la console).</summary>
public interface IModuleStatistics
{
    Task<IReadOnlyList<LabelCount>> CountTablesAsync(CancellationToken ct);
}
