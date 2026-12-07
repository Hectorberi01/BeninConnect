namespace BeninConnect.Host;

public static class AppLinks
{
    /// <summary>Chemins ouverts dans l'application (le reste du site reste dans le navigateur).</summary>
    private static readonly string[] Paths = ["/post/*", "/user/*", "/events/*", "/community/*"];

    public static void MapAppLinks(this WebApplication app)
    {
        var settings = app.Configuration.GetSection(AppLinkSettings.Section).Get<AppLinkSettings>() ?? new AppLinkSettings();

        app.MapGet("/.well-known/apple-app-site-association", () => string.IsNullOrWhiteSpace(settings.AppleTeamId)
                ? Results.NotFound()
                : Results.Json(new
                {
                    applinks = new
                    {
                        details = new[]
                        {
                            new { appIDs = new[] { $"{settings.AppleTeamId.Trim()}.{settings.IosBundleId}" }, components = Paths.Select(p => new Dictionary<string, string> { ["/"] = p }) }
                        }
                    }
                }))
            .AllowAnonymous().ExcludeFromDescription();

        app.MapGet("/.well-known/assetlinks.json", () =>
            {
                var prints = settings.AndroidCertSha256.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
                return prints.Length == 0
                    ? Results.NotFound()
                    : Results.Json(new[]
                    {
                        new
                        {
                            relation = new[] { "delegate_permission/common.handle_all_urls" },
                            target = new { @namespace = "android_app", package_name = settings.AndroidPackage, sha256_cert_fingerprints = prints }
                        }
                    });
            })
            .AllowAnonymous().ExcludeFromDescription();
    }
}
