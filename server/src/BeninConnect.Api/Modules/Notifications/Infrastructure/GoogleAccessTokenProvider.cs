using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.Extensions.Logging;
using BeninConnect.Modules.Notifications.Infrastructure.Dtos;

namespace BeninConnect.Modules.Notifications.Infrastructure;

/// <summary>
/// Jeton OAuth 2.0 de l'API FCM : assertion JWT signée (RS256) avec la clé du compte de service, échangée chez Google.
/// Gardé jusqu'à 5 minutes avant son expiration.
/// </summary>
public sealed class GoogleAccessTokenProvider(IHttpClientFactory http, TimeProvider clock, ILogger<GoogleAccessTokenProvider> logger)
{
    public const string ClientName = "google-oauth";
    public const string TokenUrl = "https://oauth2.googleapis.com/token";
    public const string FcmScope = "https://www.googleapis.com/auth/firebase.messaging";

    private readonly SemaphoreSlim _lock = new(1, 1);
    private string? _token;
    private DateTimeOffset _expiresAt;

    public async Task<string?> GetAsync(GoogleServiceAccount account, CancellationToken ct)
    {
        await _lock.WaitAsync(ct);
        try
        {
            var now = clock.GetUtcNow();
            if (_token is not null && now < _expiresAt - TimeSpan.FromMinutes(5))
            {
                return _token;
            }

            var form = new FormUrlEncodedContent(new Dictionary<string, string>
            {
                ["grant_type"] = "urn:ietf:params:oauth:grant-type:jwt-bearer",
                ["assertion"] = CreateAssertion(account, now)
            });
            using var response = await http.CreateClient(ClientName).PostAsync(TokenUrl, form, ct);
            if (!response.IsSuccessStatusCode)
            {
                logger.LogError("Jeton Google refusé : {Status} {Body}", (int)response.StatusCode, await response.Content.ReadAsStringAsync(ct));
                return null;
            }

            var token = await response.Content.ReadFromJsonAsync<TokenResponse>(ct);
            _token = token?.AccessToken;
            _expiresAt = now.AddSeconds(token?.ExpiresIn ?? 0);
            return _token;
        }
        finally
        {
            _lock.Release();
        }
    }

    /// <summary>JWT « header.claims.signature » attendu par Google (valable une heure).</summary>
    public static string CreateAssertion(GoogleServiceAccount account, DateTimeOffset now)
    {
        var header = Base64Url(JsonSerializer.SerializeToUtf8Bytes(new { alg = "RS256", typ = "JWT" }));
        var claims = Base64Url(JsonSerializer.SerializeToUtf8Bytes(new
        {
            iss = account.ClientEmail,
            scope = FcmScope,
            aud = TokenUrl,
            iat = now.ToUnixTimeSeconds(),
            exp = now.AddHours(1).ToUnixTimeSeconds()
        }));
        var unsigned = $"{header}.{claims}";
        using var rsa = RSA.Create();
        rsa.ImportFromPem(account.PrivateKey);
        var signature = rsa.SignData(Encoding.ASCII.GetBytes(unsigned), HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1);
        return $"{unsigned}.{Base64Url(signature)}";
    }

    private static string Base64Url(byte[] bytes) => Convert.ToBase64String(bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_');

    private sealed record TokenResponse(
        [property: JsonPropertyName("access_token")] string? AccessToken,
        [property: JsonPropertyName("expires_in")] int ExpiresIn);
}
