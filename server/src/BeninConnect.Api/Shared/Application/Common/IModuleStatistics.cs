namespace BeninConnect.Shared.Application;

/// <summary>Volumétrie d'un module (page Système de la console).</summary>
public interface IModuleStatistics
{
    Task<IReadOnlyList<LabelCount>> CountTablesAsync(CancellationToken ct);
}
