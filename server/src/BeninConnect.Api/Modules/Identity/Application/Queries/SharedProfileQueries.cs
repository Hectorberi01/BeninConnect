using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Application;

/// <summary>null : membre introuvable ou supprimé.</summary>
public sealed record GetSharedProfileQuery(Guid Id) : IQuery<SharedProfileDto?>;
