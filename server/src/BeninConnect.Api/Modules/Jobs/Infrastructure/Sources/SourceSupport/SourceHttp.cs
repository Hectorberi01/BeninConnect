using System.Net;
using System.Text.Json;
using BeninConnect.Modules.Jobs.Application;
using BeninConnect.Modules.Jobs.Application.Abstractions;

namespace BeninConnect.Modules.Jobs.Infrastructure.Sources.SourceSupport;

/// <summary>Appels HTTP des sources : pause entre appels, 429/503 réessayés après Retry-After (3 fois au plus).</summary>
public sealed class SourceHttp(JobsOptions options, TimeProvider clock)
{
    private static readonly TimeSpan MaxWait = TimeSpan.FromSeconds(60);

    public async Task<HttpResponseMessage> SendAsync(HttpClient http, Func<HttpRequestMessage> build, CancellationToken ct)
    {
        for (var attempt = 0; ; attempt++)
        {
            if (options.RequestDelayMs > 0)
            {
                await Task.Delay(TimeSpan.FromMilliseconds(options.RequestDelayMs), clock, ct);
            }

            var response = await http.SendAsync(build(), HttpCompletionOption.ResponseHeadersRead, ct);
            if (response.StatusCode is not (HttpStatusCode.TooManyRequests or HttpStatusCode.ServiceUnavailable) || attempt >= options.MaxRetries)
            {
                return response;
            }

            var wait = response.Headers.RetryAfter?.Delta
                       ?? (response.Headers.RetryAfter?.Date is { } date ? date - clock.GetUtcNow() : (TimeSpan?)null)
                       ?? TimeSpan.FromSeconds(2 << attempt);
            response.Dispose();
            await Task.Delay(wait < TimeSpan.Zero ? TimeSpan.Zero : wait > MaxWait ? MaxWait : wait, clock, ct);
        }
    }

    public static async Task<JsonDocument> ReadJsonAsync(HttpResponseMessage response, string source, CancellationToken ct)
    {
        if (!response.IsSuccessStatusCode)
        {
            throw new HttpRequestException($"{source} : réponse {(int)response.StatusCode} {response.ReasonPhrase}", null, response.StatusCode);
        }

        await using var stream = await response.Content.ReadAsStreamAsync(ct);
        return await JsonDocument.ParseAsync(stream, cancellationToken: ct);
    }
}
