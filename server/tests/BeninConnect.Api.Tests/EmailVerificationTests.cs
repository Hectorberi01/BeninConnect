using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;

namespace BeninConnect.Api.Tests;

/// <summary>Audit de sécurité du 13/11, constat 1 : verify-email ne délivre jamais de jeton pour un compte déjà vérifié.</summary>
[Collection(ApiCollection.Name)]
public sealed class EmailVerificationTests(ApiFactory factory)
{
    [Fact]
    public async Task Verifying_an_already_verified_account_is_refused_without_token()
    {
        var response = await factory.CreateClient().PostAsJsonAsync("api/auth/verify-email", new { email = "demo@beninconnect.test", code = "123456" });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.DoesNotContain("\"token\"", await response.Content.ReadAsStringAsync(), StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public async Task A_new_member_verifies_once_then_must_sign_in()
    {
        var http = factory.CreateClient();
        var email = $"verif.{Guid.NewGuid():N}@exemple.test";
        (await http.PostAsJsonAsync("api/auth/register",
            new { firstName = "Test", lastName = "Vérif", email, country = "Bénin", city = "Cotonou", password = "Motdepasse1" })).EnsureSuccessStatusCode();

        Assert.Equal(HttpStatusCode.OK, (await http.PostAsJsonAsync("api/auth/verify-email", new { email, code = "123456" })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await http.PostAsJsonAsync("api/auth/verify-email", new { email, code = "123456" })).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await http.PostAsJsonAsync("api/auth/login", new { email, password = "Motdepasse1" })).StatusCode);
    }

    /// <summary>Événement de domaine EmailVerified → MemberVerified (même transaction) → notification de bienvenue.</summary>
    [Fact]
    public async Task Verifying_the_email_sends_the_welcome_notification()
    {
        var http = factory.CreateClient();
        var email = $"bienvenue.{Guid.NewGuid():N}@exemple.test";
        (await http.PostAsJsonAsync("api/auth/register",
            new { firstName = "Test", lastName = "Bienvenue", email, country = "Bénin", city = "Cotonou", password = "Motdepasse1" })).EnsureSuccessStatusCode();

        var verified = await http.PostAsJsonAsync("api/auth/verify-email", new { email, code = "123456" });
        verified.EnsureSuccessStatusCode();
        http.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", (await verified.Content.ReadFromJsonAsync<TokenView>())!.Token);

        var notifications = (await http.GetFromJsonAsync<List<NotificationView>>("api/notifications"))!;
        Assert.Single(notifications, n => n.Title == "Bienvenue sur BéninConnect");
    }

    private sealed record TokenView(string Token);

    private sealed record NotificationView(string Title);
}
