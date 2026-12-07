using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

/// <summary>Module activé par l'équipe : affiché dans l'application et utilisable.</summary>
public sealed record GetVoyagesStatusQuery : IQuery<VoyagesStatusDto>;
