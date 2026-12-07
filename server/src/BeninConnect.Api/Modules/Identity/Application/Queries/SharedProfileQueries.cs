using BeninConnect.Shared.Application;
using BeninConnect.Modules.Identity.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.Queries;

/// <summary>null : membre introuvable ou supprimé.</summary>
public sealed record GetSharedProfileQuery(Guid Id) : IQuery<SharedProfileDto?>;
