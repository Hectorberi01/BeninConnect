using BeninConnect.Modules.Administration.Domain.ValueObjects;

namespace BeninConnect.Modules.Administration.Domain;

/// <summary>
/// Bannière de l'accueil : une image créée hors de l'application (format 16:9), avec des boutons
/// facultatifs posés en bas et un lien facultatif sur toute l'image.
/// </summary>
public sealed class HomeBanner
{
    private HomeBanner()
    {
    }

    public Guid Id { get; private set; }

    /// <summary>Nom dans la console, lu aussi par les lecteurs d'écran.</summary>
    public string Title { get; private set; } = default!;

    public string ImagePath { get; private set; } = default!;

    /// <summary>Destination quand on touche l'image (hors boutons) ; null : aucune.</summary>
    public string? Target { get; private set; }

    public IReadOnlyList<BannerAction> Actions { get; private set; } = new List<BannerAction>();
    public bool IsActive { get; private set; }
    public int Position { get; private set; }
    public DateTimeOffset? StartsAt { get; private set; }
    public DateTimeOffset? EndsAt { get; private set; }
    public DateTimeOffset CreatedAt { get; private set; }
    public DateTimeOffset UpdatedAt { get; private set; }
    public string UpdatedBy { get; private set; } = string.Empty;

    public static HomeBanner Create(BannerContent content, int position, string by, DateTimeOffset now)
    {
        var banner = new HomeBanner { Id = Guid.NewGuid(), Position = position, CreatedAt = now };
        banner.Update(content, by, now);
        return banner;
    }

    /// <summary>Renvoie l'ancienne image si elle est remplacée (à libérer).</summary>
    public string? Update(BannerContent c, string by, DateTimeOffset now)
    {
        BannerRules.Validate(c);
        var previous = ImagePath is not null && ImagePath != c.ImagePath ? ImagePath : null;
        (Title, ImagePath, Target) = (c.Title.Trim(), c.ImagePath, string.IsNullOrWhiteSpace(c.Target) ? null : c.Target.Trim());
        Actions = c.Actions.Select(a => a with { Label = a.Label.Trim(), Target = a.Target.Trim() }).ToList();
        (IsActive, StartsAt, EndsAt, UpdatedBy, UpdatedAt) = (c.IsActive, c.StartsAt, c.EndsAt, by, now);
        return previous;
    }

    public void MoveTo(int position) => Position = position;
}
