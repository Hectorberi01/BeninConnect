using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Media.Contracts.Events;

/// <summary>Photos qui ne sont plus utilisées (publication ou compte supprimé) : effacées du stockage.</summary>
public sealed record ImagesReleased(IReadOnlyList<string> Paths) : IIntegrationEvent;

/// <summary>Pièces jointes privées qui ne sont plus utilisées (message ou conversation supprimés).</summary>
public sealed record AttachmentsReleased(IReadOnlyList<string> Names) : IIntegrationEvent;
