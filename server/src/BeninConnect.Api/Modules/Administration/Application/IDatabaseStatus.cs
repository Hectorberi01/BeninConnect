namespace BeninConnect.Modules.Administration.Application;

/// <summary>État de la base PostgreSQL (page Système de la console).</summary>
public interface IDatabaseStatus
{
    string DatabaseName { get; }

    Task<bool> CanConnectAsync(CancellationToken ct);
}
