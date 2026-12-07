using BeninConnect.Shared.Application;
using BeninConnect.Modules.Events.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Events.Application.Queries;

/// <summary>null : introuvable ou réservé aux membres d'une communauté privée.</summary>
public sealed record GetSharedEventQuery(Guid Id) : IQuery<SharedEventDto?>;
