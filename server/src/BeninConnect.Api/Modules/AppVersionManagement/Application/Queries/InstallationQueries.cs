using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.AppVersionManagement.Application;

/// <summary>Ancienne route (applications d'avant le suivi des installations) : version minimale seulement.</summary>
public sealed record GetMinimumVersionQuery(string? Platform) : IQuery<string?>;
