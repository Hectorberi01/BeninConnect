using BeninConnect.Modules.AppVersionManagement.Domain;

namespace BeninConnect.Modules.AppVersionManagement.Application.Abstractions;

/// <summary>Fonctions pures partagées par les cas d'usage.</summary>
public static class AppVersionsData
{
    /// <summary>« UP_TO_DATE », « UPDATE_AVAILABLE », « UPDATE_REQUIRED », « UNKNOWN » (réponse de l'application).</summary>
    public static string Code(UpdateStatus status) => status switch
    {
        UpdateStatus.UpToDate => "UP_TO_DATE",
        UpdateStatus.UpdateAvailable => "UPDATE_AVAILABLE",
        UpdateStatus.UpdateRequired => "UPDATE_REQUIRED",
        _ => "UNKNOWN",
    };

    /// <summary>Installation la plus récente de chaque membre et plateforme (une réinstallation remplace l'ancienne).</summary>
    public static IEnumerable<T> LatestPerUserAndPlatform<T>(IEnumerable<T> rows, Func<T, Guid> user, Func<T, string> platform, Func<T, DateTimeOffset> seen) =>
        rows.GroupBy(r => (user(r), platform(r))).Select(g => g.MaxBy(seen)!);
}
