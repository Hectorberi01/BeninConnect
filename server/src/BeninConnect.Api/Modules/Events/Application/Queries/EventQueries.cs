using BeninConnect.Modules.Events.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Events.Application;

public sealed record GetEventsQuery(string? Search, string? Category, string? City, EventPeriod Period) : IQuery<IReadOnlyList<EventDto>>;

public sealed record GetEventQuery(Guid Id) : IQuery<EventDto>;

public sealed record GetCommunityEventsQuery(Guid CommunityId) : IQuery<IReadOnlyList<EventDto>>;

public sealed record GetParticipantEventsQuery(Guid UserId) : IQuery<IReadOnlyList<EventDto>>;

public sealed record GetEventCategoriesQuery : IQuery<IReadOnlyList<string>>;

public sealed record GetEventCitiesQuery : IQuery<IReadOnlyList<string>>;
