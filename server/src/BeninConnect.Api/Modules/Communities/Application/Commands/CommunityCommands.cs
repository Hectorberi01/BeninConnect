using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Communities.Application.Communities;
using BeninConnect.Modules.Communities.Application.Dtos;
using BeninConnect.Modules.Communities.Domain.Communities;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application.Commands;

public sealed record CreateCommunityCommand(
    string Name, string Description, string Category, string Country, string City, CommunityVisibility Visibility, string? CoverImage)
    : ICommand<CommunityDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        Rules.Length(nameof(Name), Name, "Le nom", 3, 60)
            .Concat(Rules.Length(nameof(Description), Description, "La description", 10, 500))
            .Concat(CommunitiesCatalog.Categories.Contains(Category) ? [] : new[] { (nameof(Category), "Choisissez une catégorie.") })
            .Concat(Rules.Required(nameof(Country), Country, "Le pays"))
            .Concat(Rules.Required(nameof(City), City, "La ville"))
            .Concat(Rules.ImagePath(nameof(CoverImage), CoverImage));
}

/// <summary>Photo de couverture : image proposée (Covers/…) ou envoyée (uploads/…).</summary>
public sealed record ChangeCommunityCoverCommand(Guid CommunityId, string CoverImage) : ICommand<CommunityDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        Rules.Required(nameof(CoverImage), CoverImage, "La photo").Concat(Rules.ImagePath(nameof(CoverImage), CoverImage));
}

public sealed record JoinCommunityCommand(Guid CommunityId) : ICommand<MembershipDto>;

public sealed record LeaveCommunityCommand(Guid CommunityId) : ICommand<MembershipDto>;

public sealed record CancelJoinRequestCommand(Guid CommunityId) : ICommand<MembershipDto>;
