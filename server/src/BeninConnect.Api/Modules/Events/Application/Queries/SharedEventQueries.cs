using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Events.Application;

/// <summary>null : introuvable ou réservé aux membres d'une communauté privée.</summary>
public sealed record GetSharedEventQuery(Guid Id) : IQuery<SharedEventDto?>;
