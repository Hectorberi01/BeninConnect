using System.Text.Encodings.Web;
using BeninConnect.Modules.Feed.Application;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using BeninConnect.Shared.Api;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Feed.Api;

/// <summary>
/// Page d'une publication partagée (https://monbenin.com/post/{id}, relayée par Caddy) :
/// aperçu Open Graph pour WhatsApp, Facebook, X…, bouton d'ouverture dans l'app et liens de téléchargement.
/// Seules les publications publiques et visibles sont affichées.
/// </summary>
public static class SharePage
{
    public static void Map(IEndpointRouteBuilder app)
    {
        app.MapGet("/post/{id:guid}", async (Guid id, ISender sender, ShareSettings share, CancellationToken ct) =>
            {
                if (await sender.Send(new GetSharedPostQuery(id), ct) is not { } post)
                {
                    return Results.Content(Render(share, null), "text/html; charset=utf-8", statusCode: StatusCodes.Status404NotFound);
                }

                var view = new SharedPost(id, $"{post.AuthorFirstName} {post.AuthorLastName}", post.AuthorCity, post.Content, post.ImageUrl,
                    post.AuthorAvatarUrl, post.HasVideo, post.Community, post.CreatedAt);
                return Results.Content(Render(share, view), "text/html; charset=utf-8");
            })
            .AllowAnonymous()
            .ExcludeFromDescription();
    }

    private sealed record SharedPost(
        Guid Id, string Author, string City, string Content, string? Image, string? Avatar, bool HasVideo, string? Community, DateTimeOffset CreatedAt);

    private static string Render(ShareSettings s, SharedPost? p)
    {
        var e = HtmlEncoder.Default;
        var site = s.SiteUrl.TrimEnd('/');
        var url = p is null ? site : $"{site}/post/{p.Id}";
        var excerpt = p is null ? string.Empty : p.Content.Length > 180 ? $"{p.Content[..180].TrimEnd()}…" : p.Content;
        var title = p is null ? "Publication introuvable · BéninConnect" : $"{p.Author} sur BéninConnect";
        var description = p is null
            ? "Cette publication n'existe plus ou n'est visible que dans l'application."
            : excerpt.Length > 0 ? excerpt : "Une publication de la communauté BéninConnect.";
        var image = p?.Image ?? $"{site}/img/og.jpg";
        var deepLink = p is null ? $"{s.AppScheme}://" : $"{s.AppScheme}://post/{p.Id}";
        var date = p?.CreatedAt.ToOffset(TimeSpan.FromHours(1)).ToString("d MMMM yyyy", new System.Globalization.CultureInfo("fr-FR"));
        var initials = p is null ? "" : string.Concat(p.Author.Split(' ', StringSplitOptions.RemoveEmptyEntries).Take(2).Select(w => w[0]));

        var card = p is null
            ? """<div class="card empty"><h1>Publication introuvable</h1><p>Elle a été supprimée ou n'est visible que par les membres d'une communauté. Ouvrez BéninConnect pour la retrouver.</p></div>"""
            : $"""
              <article class="card">
                <header>
                  {(p.Avatar is null ? $"<span class=\"avatar\">{e.Encode(initials)}</span>" : $"<img class=\"avatar\" src=\"{e.Encode(p.Avatar)}\" alt=\"\">")}
                  <div><strong>{e.Encode(p.Author)}</strong><span>{e.Encode(p.City)} · {e.Encode(date ?? "")}{(p.Community is null ? "" : $" · {e.Encode(p.Community)}")}</span></div>
                </header>
                <p class="content">{e.Encode(p.Content).Replace("&#xA;", "<br>")}</p>
                {(p.Image is null ? "" : $"<img class=\"photo\" src=\"{e.Encode(p.Image)}\" alt=\"Photo de la publication\">")}
                {(p.HasVideo ? "<p class=\"video\">▶ Vidéo à regarder dans l'application</p>" : "")}
              </article>
              """;

        return ShareLayout.Page(s, url, title, description, image, deepLink, card, p?.Image is not null);
    }
}
