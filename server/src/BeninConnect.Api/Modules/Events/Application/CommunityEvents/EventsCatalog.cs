using BeninConnect.Modules.Events.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Events.Application.Dtos;
using BeninConnect.Modules.Events.Domain.CommunityEvents;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Events.Application.CommunityEvents;

public static class EventsCatalog
{
    public static readonly string[] Categories = ["Culture", "Networking", "Gastronomie", "Sport", "Formation", "Entraide", "Famille"];

    /// <summary>Nécessite l'inclusion de Participants.</summary>
    public static EventDto ToDto(this CommunityEvent e) => new(
        e.Id, e.Title, e.Description, e.Category, e.City, e.Country, e.Address, e.StartsAt, e.EndsAt,
        e.OrganizerId, e.CommunityId, e.ImagePath, e.Capacity, e.Participants.Select(p => p.UserId).ToList());
}
