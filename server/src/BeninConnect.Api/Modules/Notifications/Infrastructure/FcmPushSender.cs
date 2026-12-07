using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using BeninConnect.Modules.Notifications.Application;
using Microsoft.Extensions.Logging;
using BeninConnect.Modules.Notifications.Application.Dtos;
using BeninConnect.Modules.Notifications.Application.Push;
using BeninConnect.Modules.Notifications.Infrastructure.Dtos;
using BeninConnect.Modules.Notifications.Infrastructure.PushInfrastructure;

namespace BeninConnect.Modules.Notifications.Infrastructure;

/// <summary>Firebase Cloud Messaging (API HTTP v1) pour l'app Flutter : un appel par téléphone, vers APNs ou Android.</summary>
public sealed class FcmPushSender(HttpClient http, PushSettings settings, GoogleAccessTokenProvider tokens, ILogger<FcmPushSender> logger) : IPushSender
{
    public const string BaseAddress = "https://fcm.googleapis.com/";

    public async Task<IReadOnlyList<string>> SendAsync(IReadOnlyList<PushMessage> messages, CancellationToken ct)
    {
        var account = GoogleServiceAccount.Load(settings);
        if (account is null)
        {
            logger.LogWarning("Push FCM non configuré (Push:FcmCredentialsJson) : {Count} message(s) non envoyé(s)", messages.Count);
            return [];
        }

        var accessToken = await tokens.GetAsync(account, ct);
        if (accessToken is null)
        {
            return [];
        }

        var invalid = new List<string>();
        foreach (var message in messages)
        {
            using var request = new HttpRequestMessage(HttpMethod.Post, $"v1/projects/{account.ProjectId}/messages:send")
            {
                Content = JsonContent.Create(Payload(message))
            };
            request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
            try
            {
                using var response = await http.SendAsync(request, ct);
                if (response.IsSuccessStatusCode)
                {
                    continue;
                }

                var body = await response.Content.ReadAsStringAsync(ct);
                if (IsUnregistered(response.StatusCode, body))
                {
                    invalid.Add(message.Token);
                }
                else
                {
                    logger.LogWarning("Push FCM refusé : {Status} {Body}", (int)response.StatusCode, body);
                }
            }
            catch (HttpRequestException e)
            {
                logger.LogError(e, "Service FCM injoignable");
                break;
            }
        }

        return invalid;
    }

    /// <summary>Corps « message » de l'API v1 ; les données FCM sont des chaînes non nulles.</summary>
    public static object Payload(PushMessage m) => new
    {
        message = new
        {
            token = m.Token,
            notification = new { title = m.Title, body = m.Body },
            data = m.Data.Where(d => d.Value is not null).ToDictionary(d => d.Key, d => d.Value!),
            android = new
            {
                priority = "HIGH",
                notification = new { channel_id = "default", sound = "default", notification_count = m.Badge }
            },
            apns = new { payload = new { aps = new { badge = m.Badge, sound = "default" } } }
        }
    };

    /// <summary>Application désinstallée ou jeton périmé : le téléphone est retiré.</summary>
    public static bool IsUnregistered(HttpStatusCode status, string body)
    {
        if (status == HttpStatusCode.NotFound)
        {
            return true;
        }

        try
        {
            using var doc = JsonDocument.Parse(body);
            if (!doc.RootElement.TryGetProperty("error", out var error) || !error.TryGetProperty("details", out var details))
            {
                return false;
            }

            return details.EnumerateArray().Any(d => d.TryGetProperty("errorCode", out var code) && code.GetString() == "UNREGISTERED");
        }
        catch (JsonException)
        {
            return false;
        }
    }
}
