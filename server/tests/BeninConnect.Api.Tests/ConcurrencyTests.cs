using System.Net.Http.Headers;
using System.Net.Http.Json;
using BeninConnect.Modules.Identity.Application;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using BeninConnect.Modules.Identity.Application.Abstractions;

namespace BeninConnect.Api.Tests;

/// <summary>Modifications simultanées : verrou optimiste (xmin) et compteurs atomiques.</summary>
[Collection(ApiCollection.Name)]
public sealed class ConcurrencyTests(ApiFactory factory)
{
    private sealed record TokenView(string Token);

    private sealed record PostView(Guid Id, int CommentCount, int ShareCount);

    private async Task<HttpClient> MemberAsync()
    {
        var http = factory.CreateClient();
        var email = $"concurrence.{Guid.NewGuid():N}@exemple.test";
        (await http.PostAsJsonAsync("api/auth/register",
            new { firstName = "Test", lastName = "Concurrence", email, country = "Bénin", city = "Cotonou", password = "Secret123!" })).EnsureSuccessStatusCode();
        (await http.PostAsJsonAsync("api/auth/verify-email", new { email, code = "123456" })).EnsureSuccessStatusCode();
        var login = await http.PostAsJsonAsync("api/auth/login", new { email, password = "Secret123!" });
        http.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", (await login.Content.ReadFromJsonAsync<TokenView>())!.Token);
        return http;
    }

    [Fact]
    public async Task Second_of_two_simultaneous_changes_to_a_member_is_rejected()
    {
        var email = $"verrou.{Guid.NewGuid():N}@exemple.test";
        (await factory.CreateClient().PostAsJsonAsync("api/auth/register",
            new { firstName = "Test", lastName = "Verrou", email, country = "Bénin", city = "Cotonou", password = "Secret123!" })).EnsureSuccessStatusCode();

        using var first = factory.Services.CreateScope();
        using var second = factory.Services.CreateScope();
        var dbA = first.ServiceProvider.GetRequiredService<IIdentityDb>();
        var dbB = second.ServiceProvider.GetRequiredService<IIdentityDb>();
        var a = await dbA.Users.SingleAsync(u => u.Email == email);
        var b = await dbB.Users.SingleAsync(u => u.Email == email);

        a.UpdatePrivacy(privateProfile: true, a.ShowCity, a.AllowMessages);
        await dbA.SaveChangesAsync();

        b.UpdatePrivacy(b.PrivateProfile, showCity: false, b.AllowMessages);
        await Assert.ThrowsAsync<DbUpdateConcurrencyException>(() => dbB.SaveChangesAsync());
    }

    [Fact]
    public async Task Simultaneous_comments_and_shares_are_all_counted()
    {
        var author = await MemberAsync();
        var post = (await (await author.PostAsJsonAsync("api/posts", new { content = "Publication commentée en même temps", visibility = "Public" }))
            .EnsureSuccessStatusCode().Content.ReadFromJsonAsync<PostView>())!;

        var members = await Task.WhenAll(Enumerable.Range(0, 5).Select(_ => MemberAsync()));
        await Task.WhenAll(members.SelectMany(m => new[]
        {
            m.PostAsJsonAsync($"api/posts/{post.Id}/comments", new { content = "Commentaire simultané" }),
            m.PostAsync($"api/posts/{post.Id}/share", null),
        }).Select(async request => (await request).EnsureSuccessStatusCode()));

        var after = (await author.GetFromJsonAsync<PostView>($"api/posts/{post.Id}"))!;
        Assert.Equal(5, after.CommentCount);
        Assert.Equal(5, after.ShareCount);
    }
}
