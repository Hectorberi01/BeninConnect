using System.Text.RegularExpressions;
using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Administration.Domain.ValueObjects;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Administration.Domain;

public static partial class BannerRules
{
    public const int MaxTitle = 80;
    public const int MaxLabel = 24;
    public const int MaxActions = 4;
    public const int MaxUrl = 300;
    public const int MaxBanners = 20;

    /// <summary>Format de l'image : 16:9, 1600 × 900 px conseillé, 1080 × 608 px au minimum.</summary>
    public const int RecommendedWidth = 1600;
    public const int RecommendedHeight = 900;
    public const int MinWidth = 1080;
    public const double Ratio = 16d / 9d;
    public const double RatioTolerance = 0.03;

    /// <summary>Écrans de l'application ouverts par un bouton (l'application ignore une cible qu'elle ne connaît pas).</summary>
    public static readonly string[] Screens =
    [
        "communities", "community.new", "jobs", "events", "event.new", "services", "services.offer",
        "voyages", "voyages.publish", "post.new", "search", "notifications",
    ];

    [GeneratedRegex(@"^[a-z0-9-]{1,40}$")]
    private static partial Regex IconRegex();

    [GeneratedRegex(@"^uploads/[a-f0-9]{32}\.(jpg|png|webp|heic)$")]
    private static partial Regex ImageRegex();

    public static bool IsValidTarget(string target) =>
        Screens.Contains(target)
        || (target.Length <= MaxUrl && Uri.TryCreate(target, UriKind.Absolute, out var url) && url.Scheme == Uri.UriSchemeHttps && !string.IsNullOrEmpty(url.Host));

    /// <summary>Dimensions acceptées pour l'image d'une bannière.</summary>
    public static void ValidateImageSize(int width, int height)
    {
        if (width < MinWidth || height <= 0 || Math.Abs((double)width / height / Ratio - 1) > RatioTolerance)
        {
            throw new DomainException(
                $"Image de {width} × {height} px : il faut une image au format 16:9, {RecommendedWidth} × {RecommendedHeight} px conseillé ({MinWidth} px de large au minimum).");
        }
    }

    public static void Validate(BannerContent c)
    {
        var title = c.Title?.Trim() ?? "";
        if (title.Length is < 3 or > MaxTitle)
        {
            throw new DomainException($"Le nom doit faire entre 3 et {MaxTitle} caractères.");
        }

        if (string.IsNullOrEmpty(c.ImagePath) || !ImageRegex().IsMatch(c.ImagePath))
        {
            throw new DomainException("Ajoutez l'image de la bannière.");
        }

        if (!string.IsNullOrWhiteSpace(c.Target) && !IsValidTarget(c.Target.Trim()))
        {
            throw new DomainException("Lien de l'image invalide : écran de l'application ou lien https.");
        }

        if (c.Actions.Count > MaxActions)
        {
            throw new DomainException($"{MaxActions} boutons au plus.");
        }

        foreach (var a in c.Actions)
        {
            if (string.IsNullOrWhiteSpace(a.Label) || a.Label.Trim().Length > MaxLabel)
            {
                throw new DomainException($"Chaque bouton a un libellé de {MaxLabel} caractères au plus.");
            }

            if (!IconRegex().IsMatch(a.Icon ?? ""))
            {
                throw new DomainException($"Icône invalide : {a.Icon}.");
            }

            if (!IsValidTarget(a.Target?.Trim() ?? ""))
            {
                throw new DomainException($"Destination invalide pour « {a.Label.Trim()} » : écran de l'application ou lien https.");
            }
        }

        if (c.StartsAt is { } start && c.EndsAt is { } end && end <= start)
        {
            throw new DomainException("La fin de diffusion doit être après le début.");
        }
    }
}
