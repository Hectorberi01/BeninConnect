namespace BeninConnect.Modules.Administration.Domain.ValueObjects;

/// <summary>Bouton posé sur la bannière. Target : écran de l'application (BannerRules.Screens) ou lien https.</summary>
public sealed record BannerAction(string Label, string Icon, string Target);

public sealed record BannerContent(
    string Title, string ImagePath, string? Target, IReadOnlyList<BannerAction> Actions, bool IsActive, DateTimeOffset? StartsAt, DateTimeOffset? EndsAt);
