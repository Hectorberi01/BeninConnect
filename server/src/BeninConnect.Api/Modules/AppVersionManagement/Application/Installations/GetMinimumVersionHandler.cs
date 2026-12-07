using BeninConnect.Modules.AppVersionManagement.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.AppVersionManagement.Application.Abstractions;
using BeninConnect.Modules.AppVersionManagement.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.Installations;

public sealed class GetMinimumVersionHandler(ReleaseCatalog releaseCatalog) : IRequestHandler<GetMinimumVersionQuery, string?>
{
    public async Task<string?> Handle(GetMinimumVersionQuery q, CancellationToken ct)
    {
        var releases = await releaseCatalog.GetAsync(ct);
        if (q.Platform?.Trim().ToLowerInvariant() is { } p && releases.TryGetValue(p, out var one))
        {
            return one.MinimumSupportedVersion;
        }

        // Plateforme inconnue : le plus petit minimum, pour ne jamais bloquer à tort l'autre plateforme
        return releases.Values.Any(r => r.MinimumSupportedVersion is null)
            ? null
            : releases.Values.Select(r => r.MinimumSupportedVersion!).OrderBy(v => v, Comparer<string>.Create(VersionRules.Compare)).First();
    }
}
