using System.Text.Json;
using Microsoft.EntityFrameworkCore.Metadata;

namespace BeninConnect.Host.AppReview;

public static class ReviewEnvironment
{
    public static bool IsReview(this IHostEnvironment env) => env.IsEnvironment(ReviewSettings.EnvironmentName);

    // Requêtes anonymes qui portent l'email d'un compte
    private static readonly string[] AuthPaths =
    [
        "/api/auth/login", "/api/auth/register", "/api/auth/verify-email", "/api/auth/resend-code",
        "/api/auth/forgot-password", "/api/auth/reset-password"
    ];

    /// <summary>
    /// Production : un email de revue reçoit 421 et l'adresse de l'API de revue, sans vérification du mot de passe
    /// ni création de compte. Une ancienne application affiche simplement le message.
    /// </summary>
    public static void UseReviewRedirect(this WebApplication app)
    {
        var settings = app.Configuration.GetSection(ReviewSettings.Section).Get<ReviewSettings>() ?? new ReviewSettings();
        if (app.Environment.IsReview() || string.IsNullOrWhiteSpace(settings.ApiUrl) || settings.ActiveEmails.Length == 0)
        {
            return;
        }

        app.Use(async (ctx, next) =>
        {
            if (!HttpMethods.IsPost(ctx.Request.Method) || !AuthPaths.Contains(ctx.Request.Path.Value, StringComparer.OrdinalIgnoreCase))
            {
                await next();
                return;
            }

            ctx.Request.EnableBuffering();
            var email = await ReadEmailAsync(ctx.Request);
            ctx.Request.Body.Position = 0;
            if (!settings.Redirects(email))
            {
                await next();
                return;
            }

            ctx.Response.StatusCode = StatusCodes.Status421MisdirectedRequest;
            await ctx.Response.WriteAsJsonAsync(new
            {
                title = "Compte de démonstration",
                status = 421,
                detail = "Ce compte de démonstration nécessite la dernière version de l'application.",
                redirect = settings.ApiUrl!.TrimEnd('/')
            }, (JsonSerializerOptions?)null, "application/problem+json");
        });
    }

    private static async Task<string?> ReadEmailAsync(HttpRequest request)
    {
        try
        {
            using var doc = await JsonDocument.ParseAsync(request.Body);
            foreach (var p in doc.RootElement.EnumerateObject())
            {
                if (string.Equals(p.Name, "email", StringComparison.OrdinalIgnoreCase) && p.Value.ValueKind == JsonValueKind.String)
                {
                    return p.Value.GetString();
                }
            }
        }
        catch (JsonException)
        {
            // corps invalide : l'endpoint répondra lui-même
        }

        return null;
    }
}
