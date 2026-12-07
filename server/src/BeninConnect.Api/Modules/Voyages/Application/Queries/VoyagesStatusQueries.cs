using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Queries;

/// <summary>Module activé par l'équipe : affiché dans l'application et utilisable.</summary>
public sealed record GetVoyagesStatusQuery : IQuery<VoyagesStatusDto>;
