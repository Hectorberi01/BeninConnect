using Microsoft.Extensions.DependencyInjection;

namespace BeninConnect.Shared.Infrastructure.Outbox.Dtos;

/// <summary>Base de l'outbox : un module sur la même base écrit ses événements dans sa propre transaction.</summary>
public sealed record OutboxDatabase(string ConnectionString);

/// <summary>Strict (développement, tests) : un événement publié après le dernier enregistrement de la requête lève une exception ; sinon journalisé.</summary>
public sealed record OutboxOrdering(bool Strict);
