using BeninConnect.Shared.Application;
using BeninConnect.Modules.Events.Application.CommunityEvents;
using BeninConnect.Modules.Events.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.Commands;

public sealed record CreateEventCommand(
    string Title, string Description, string Category, string City, string Country, string Address,
    DateTimeOffset StartsAt, DateTimeOffset EndsAt, int? Capacity, Guid? CommunityId, string? ImagePath)
    : ICommand<EventDto>, IValidatable
{
    public IEnumerable<(string, string)> Validate() =>
        Rules.Length(nameof(Title), Title, "Le titre", 5, 80)
            .Concat(Rules.Length(nameof(Description), Description, "La description", 20, 1000))
            .Concat(EventsCatalog.Categories.Contains(Category) ? [] : new[] { (nameof(Category), "Choisissez une catégorie.") })
            .Concat(Rules.Required(nameof(City), City, "La ville"))
            .Concat(Rules.Required(nameof(Address), Address, "L'adresse"));
}

public sealed record ToggleParticipationCommand(Guid EventId) : ICommand<ParticipationDto>;
