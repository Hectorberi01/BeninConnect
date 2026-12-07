using System.Text.Encodings.Web;
using BeninConnect.Modules.Identity.Application;
using BeninConnect.Shared.Api;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Api;

/// <summary>Page publique d'un profil (QR code, https://monbenin.com/user/{id}) : prénom, initiale du nom, ville et photo seulement.</summary>
public static class ProfileSharePage
{
    public static void Map(IEndpointRouteBuilder app)
    {
        app.MapGet("/user/{id:guid}", async (Guid id, ISender sender, ShareSettings share, CancellationToken ct) =>
            {
                var user = await sender.Send(new GetSharedProfileQuery(id), ct);
                var site = share.SiteUrl.TrimEnd('/');
                if (user is null)
                {
                    return Results.Content(ShareLayout.Page(share, site, "Membre introuvable · BéninConnect", "Ce profil n'existe plus.", $"{site}/img/og.jpg",
                        $"{share.AppScheme}://", """<div class="card empty"><h1>Membre introuvable</h1><p>Ce profil a été supprimé.</p></div>""", false),
                        "text/html; charset=utf-8", statusCode: StatusCodes.Status404NotFound);
                }

                var e = HtmlEncoder.Default;
                var name = $"{user.FirstName} {(user.LastName.Length > 0 ? user.LastName[0] + "." : "")}".Trim();
                var avatar = user.AvatarUrl;
                var initials = $"{user.FirstName.FirstOrDefault()}{user.LastName.FirstOrDefault()}";
                var card = $"""
                    <div class="card profile">
                      {(avatar is null ? $"<span class=\"avatar big\" style=\"background:{e.Encode(user.AvatarColor)}\">{e.Encode(initials)}</span>" : $"<img class=\"avatar big\" src=\"{e.Encode(avatar)}\" alt=\"\">")}
                      <h1>{e.Encode(name)}</h1>
                      <p>{e.Encode(user.City)}{(user.Country.Length > 0 ? $", {e.Encode(user.Country)}" : "")}</p>
                      <p class="muted">Membre de BéninConnect</p>
                    </div>
                    """;
                return Results.Content(ShareLayout.Page(share, $"{site}/user/{id}", $"{name} sur BéninConnect",
                    $"Retrouvez {user.FirstName} sur BéninConnect, la communauté de la diaspora béninoise.", avatar ?? $"{site}/img/og.jpg",
                    $"{share.AppScheme}://user/{id}", card, false), "text/html; charset=utf-8");
            })
            .AllowAnonymous()
            .ExcludeFromDescription();
    }
}
