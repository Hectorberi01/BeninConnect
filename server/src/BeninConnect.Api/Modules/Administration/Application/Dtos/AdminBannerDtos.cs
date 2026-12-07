using BeninConnect.Modules.Administration.Domain;
using BeninConnect.Modules.Administration.Application.AdminBanners;
using BeninConnect.Modules.Administration.Domain.ValueObjects;

namespace BeninConnect.Modules.Administration.Application.Dtos;

public sealed record BannerDto(
    Guid Id, string Title, string ImagePath, string? Target, IReadOnlyList<BannerAction> Actions, bool IsActive, int Position,
    DateTimeOffset? StartsAt, DateTimeOffset? EndsAt, BannerStatus Status, DateTimeOffset UpdatedAt, string UpdatedBy);

/// <summary>Bannière vue par l'application (seulement celles en ligne). Image au format 16:9.</summary>
public sealed record AppBannerDto(Guid Id, string Title, string ImagePath, string? Target, IReadOnlyList<BannerAction> Actions);

public sealed record BannerInput(
    string Title, string? ImagePath, string? Target, IReadOnlyList<BannerAction>? Actions, bool IsActive, DateTimeOffset? StartsAt, DateTimeOffset? EndsAt)
{
    public BannerContent ToContent() => new(Title ?? "", ImagePath ?? "", Target, Actions ?? [], IsActive, StartsAt, EndsAt);
}

public sealed record BannerImageDto(string Path, int Width, int Height);
