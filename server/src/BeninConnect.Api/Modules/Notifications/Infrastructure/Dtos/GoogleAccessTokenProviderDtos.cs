using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;
using BeninConnect.Modules.Notifications.Infrastructure.PushInfrastructure;

namespace BeninConnect.Modules.Notifications.Infrastructure.Dtos;

/// <summary>Compte de service Firebase (extrait du JSON téléchargé dans la console).</summary>
public sealed record GoogleServiceAccount(
    [property: JsonPropertyName("project_id")] string ProjectId,
    [property: JsonPropertyName("client_email")] string ClientEmail,
    [property: JsonPropertyName("private_key")] string PrivateKey)
{
    public static GoogleServiceAccount? Load(PushSettings settings)
    {
        var json = !string.IsNullOrWhiteSpace(settings.FcmCredentialsJson)
            ? settings.FcmCredentialsJson
            : !string.IsNullOrWhiteSpace(settings.FcmCredentialsPath) && File.Exists(settings.FcmCredentialsPath)
                ? File.ReadAllText(settings.FcmCredentialsPath)
                : null;
        return json is null ? null : JsonSerializer.Deserialize<GoogleServiceAccount>(json);
    }
}
