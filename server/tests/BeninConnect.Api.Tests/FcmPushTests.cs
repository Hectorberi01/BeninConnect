using System.Net;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using BeninConnect.Modules.Notifications.Application;
using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Modules.Notifications.Infrastructure;
using BeninConnect.Modules.Notifications.Application.Dtos;
using BeninConnect.Modules.Notifications.Infrastructure.Dtos;

namespace BeninConnect.Api.Tests;

/// <summary>Push de l'app Flutter : jetons FCM, aiguillage, message v1, assertion OAuth.</summary>
public sealed class FcmPushTests
{
    private const string FcmToken = "dQw4w9WgXcQ:APA91bHun4MxP5egoKMwt2KZFBaFUH-1RYqx_example_token_value_1234567890";

    private static PushMessage Message(string token) =>
        new(token, "Titre", "Texte", 3, new Dictionary<string, string?> { ["target"] = "Post", ["targetId"] = null });

    [Fact]
    public void Expo_and_fcm_tokens_are_both_accepted()
    {
        Assert.True(PushDevice.IsValidToken("ExponentPushToken[abc]"));
        Assert.True(PushDevice.IsValidToken(FcmToken));
        Assert.False(PushDevice.IsValidToken("pas-un-jeton"));
        Assert.False(PushDevice.IsValidToken("jeton avec espaces et caractères interdits !"));
        Assert.True(PushDevice.IsExpoToken("ExpoPushToken[abc]"));
        Assert.False(PushDevice.IsExpoToken(FcmToken));
    }

    [Fact]
    public void Messages_are_routed_by_token_kind()
    {
        var (expo, fcm) = RoutingPushSender.Split([Message("ExponentPushToken[a]"), Message(FcmToken)]);
        Assert.Equal("ExponentPushToken[a]", Assert.Single(expo).Token);
        Assert.Equal(FcmToken, Assert.Single(fcm).Token);
    }

    [Fact]
    public void Fcm_payload_has_string_data_and_badge()
    {
        var json = JsonSerializer.SerializeToElement(FcmPushSender.Payload(Message(FcmToken))).GetProperty("message");
        Assert.Equal(FcmToken, json.GetProperty("token").GetString());
        Assert.Equal("Titre", json.GetProperty("notification").GetProperty("title").GetString());
        Assert.Equal("Post", json.GetProperty("data").GetProperty("target").GetString());
        Assert.False(json.GetProperty("data").TryGetProperty("targetId", out _));
        Assert.Equal(3, json.GetProperty("apns").GetProperty("payload").GetProperty("aps").GetProperty("badge").GetInt32());
        Assert.Equal("default", json.GetProperty("android").GetProperty("notification").GetProperty("channel_id").GetString());
    }

    [Fact]
    public void Unregistered_tokens_are_detected()
    {
        const string unregistered = """{"error":{"code":404,"status":"NOT_FOUND","details":[{"errorCode":"UNREGISTERED"}]}}""";
        Assert.True(FcmPushSender.IsUnregistered(HttpStatusCode.NotFound, unregistered));
        Assert.True(FcmPushSender.IsUnregistered(HttpStatusCode.BadRequest, unregistered));
        Assert.False(FcmPushSender.IsUnregistered(HttpStatusCode.BadRequest, """{"error":{"status":"INVALID_ARGUMENT"}}"""));
        Assert.False(FcmPushSender.IsUnregistered(HttpStatusCode.InternalServerError, "pas du json"));
    }

    [Fact]
    public void Oauth_assertion_is_a_signed_jwt_for_the_fcm_scope()
    {
        using var rsa = RSA.Create(2048);
        var account = new GoogleServiceAccount("projet-test", "push@projet-test.iam.gserviceaccount.com", rsa.ExportPkcs8PrivateKeyPem());
        var now = new DateTimeOffset(2026, 12, 3, 12, 0, 0, TimeSpan.Zero);

        var parts = GoogleAccessTokenProvider.CreateAssertion(account, now).Split('.');
        Assert.Equal(3, parts.Length);
        var claims = JsonDocument.Parse(FromBase64Url(parts[1])).RootElement;
        Assert.Equal(account.ClientEmail, claims.GetProperty("iss").GetString());
        Assert.Equal(GoogleAccessTokenProvider.FcmScope, claims.GetProperty("scope").GetString());
        Assert.Equal(now.AddHours(1).ToUnixTimeSeconds(), claims.GetProperty("exp").GetInt64());
        Assert.True(rsa.VerifyData(
            Encoding.ASCII.GetBytes($"{parts[0]}.{parts[1]}"), FromBase64Url(parts[2]), HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1));
    }

    private static byte[] FromBase64Url(string value)
    {
        var s = value.Replace('-', '+').Replace('_', '/');
        return Convert.FromBase64String(s.PadRight(s.Length + ((4 - (s.Length % 4)) % 4), '='));
    }
}
