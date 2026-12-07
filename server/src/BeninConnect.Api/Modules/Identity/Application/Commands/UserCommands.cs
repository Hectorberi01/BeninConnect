using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Contracts.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Commands;

public sealed record UpdateProfileCommand(
    string FirstName, string LastName, string Profession, string Country, string City, string Bio, IReadOnlyList<string> Interests,
    string? AvatarImage = null, string? CoverImage = null)
    : ICommand<UserDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        Rules.Length(nameof(FirstName), FirstName, "Le prénom", 2, 40)
            .Concat(Rules.Length(nameof(LastName), LastName, "Le nom", 2, 40))
            .Concat(Rules.Required(nameof(Country), Country, "Le pays"))
            .Concat(Rules.Required(nameof(City), City, "La ville"))
            .Concat(Rules.ImagePath(nameof(AvatarImage), AvatarImage))
            .Concat(Rules.ImagePath(nameof(CoverImage), CoverImage))
            .Concat(Extra());

    private IEnumerable<(string, string)> Extra()
    {
        if ((Bio?.Length ?? 0) > 300)
        {
            yield return (nameof(Bio), "La biographie ne doit pas dépasser 300 caractères.");
        }

        if ((Interests ?? []).Except(IdentityCatalog.Interests).Any())
        {
            yield return (nameof(Interests), "Centre d'intérêt inconnu.");
        }
    }
}
