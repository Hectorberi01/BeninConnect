using BeninConnect.Shared.Application;
using BeninConnect.Modules.Communities.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Communities.Application.Queries;

/// <summary>null : introuvable.</summary>
public sealed record GetSharedCommunityQuery(Guid Id) : IQuery<SharedCommunityDto?>;
