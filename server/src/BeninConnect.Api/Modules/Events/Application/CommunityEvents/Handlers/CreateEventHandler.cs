using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Events.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Events.Application.Commands;
using BeninConnect.Modules.Events.Application.Dtos;
using BeninConnect.Modules.Events.Domain.CommunityEvents;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.CommunityEvents.Handlers;

public sealed class CreateEventHandler(IEventsDb db, ICommunityDirectory communityDirectory, ICurrentUser me, TimeProvider clock) : IRequestHandler<CreateEventCommand, EventDto>
{
    public async Task<EventDto> Handle(CreateEventCommand request, CancellationToken ct)
    {
        if (request.CommunityId is { } communityId
            && !await communityDirectory.IsMemberAsync(communityId, me.Id, ct))
        {
            throw new ForbiddenException("Rejoignez la communauté pour y organiser un événement.");
        }

        var created = CommunityEvent.Create(
            Guid.NewGuid(), request.Title, request.Description, request.Category, request.City, request.Country ?? "",
            request.Address, request.StartsAt.ToUniversalTime(), request.EndsAt.ToUniversalTime(), me.Id, request.CommunityId,
            request.ImagePath ?? "Events/event_01.jpg", request.Capacity, clock.GetUtcNow());

        db.Events.Add(created);
        await db.SaveChangesAsync(ct);
        return created.ToDto();
    }
}
