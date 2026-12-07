using System.Threading.RateLimiting;
using BeninConnect.Shared.Infrastructure;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using Npgsql;
using BeninConnect.Shared.Infrastructure.Dtos;

namespace BeninConnect.Host;

/// <summary>/health : chaque base de module joignable.</summary>
public sealed class DatabaseHealthCheck(IServiceProvider services, IEnumerable<ModuleDatabase> databases) : IHealthCheck
{
    public async Task<HealthCheckResult> CheckHealthAsync(HealthCheckContext context, CancellationToken ct = default)
    {
        foreach (var module in databases)
        {
            if (!await ((DbContext)services.GetRequiredService(module.ContextType)).Database.CanConnectAsync(ct))
            {
                return HealthCheckResult.Unhealthy($"Base du module {module.Module} injoignable");
            }
        }

        return HealthCheckResult.Healthy();
    }
}
