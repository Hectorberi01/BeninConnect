using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.Queries;

/// <summary>Ancienne route (applications d'avant le suivi des installations) : version minimale seulement.</summary>
public sealed record GetMinimumVersionQuery(string? Platform) : IQuery<string?>;
