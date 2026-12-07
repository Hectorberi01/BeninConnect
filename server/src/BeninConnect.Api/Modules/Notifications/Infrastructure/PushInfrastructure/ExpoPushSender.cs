using System.Net.Http.Json;
using System.Text.Json.Serialization;
using BeninConnect.Modules.Notifications.Application;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using BeninConnect.Modules.Notifications.Application.Dtos;
using BeninConnect.Modules.Notifications.Application.Push;

namespace BeninConnect.Modules.Notifications.Infrastructure.PushInfrastructure;

/// <summary>Service push d'Expo (relaie vers APNs et FCM). https://docs.expo.dev/push-notifications/sending-notifications/</summary>
public sealed class ExpoPushSender(HttpClient http, PushSettings settings, ILogger<ExpoPushSender> logger) : IPushSender
{
    public const string BaseAddress = "https://exp.host/--/api/v2/";
    private const int BatchSize = 100; // limite Expo par requête

    public async Task<IReadOnlyList<string>> SendAsync(IReadOnlyList<PushMessage> messages, CancellationToken ct)
    {
        var invalid = new List<string>();
        foreach (var batch in messages.Chunk(BatchSize))
        {
            using var request = new HttpRequestMessage(HttpMethod.Post, "push/send")
            {
                Content = JsonContent.Create(batch.Select(m => new
                {
                    to = m.Token,
                    title = m.Title,
                    body = m.Body,
                    data = m.Data,
                    badge = m.Badge,
                    sound = "default",
                    channelId = "default",
                    priority = "high"
                }))
            };
            if (!string.IsNullOrWhiteSpace(settings.ExpoAccessToken))
            {
                request.Headers.Authorization = new("Bearer", settings.ExpoAccessToken);
            }

            try
            {
                using var response = await http.SendAsync(request, ct);
                if (!response.IsSuccessStatusCode)
                {
                    logger.LogError("Expo push refusé : {Status} {Body}", (int)response.StatusCode, await response.Content.ReadAsStringAsync(ct));
                    continue;
                }

                var result = await response.Content.ReadFromJsonAsync<ExpoResponse>(ct);
                foreach (var (ticket, message) in (result?.Data ?? []).Zip(batch))
                {
                    if (ticket.Status != "error")
                    {
                        continue;
                    }

                    if (ticket.Details?.Error == "DeviceNotRegistered")
                    {
                        invalid.Add(message.Token);
                    }
                    else
                    {
                        logger.LogWarning("Push refusé pour {Token} : {Error} {Message}", message.Token, ticket.Details?.Error, ticket.Message);
                    }
                }
            }
            catch (HttpRequestException e)
            {
                logger.LogError(e, "Service push Expo injoignable");
            }
        }

        return invalid;
    }

    private sealed record ExpoResponse([property: JsonPropertyName("data")] List<ExpoTicket>? Data);

    private sealed record ExpoTicket(
        [property: JsonPropertyName("status")] string Status,
        [property: JsonPropertyName("message")] string? Message,
        [property: JsonPropertyName("details")] ExpoTicketDetails? Details);

    private sealed record ExpoTicketDetails([property: JsonPropertyName("error")] string? Error);
}
