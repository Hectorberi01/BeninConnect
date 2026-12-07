using BeninConnect.Shared.Application;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Queries;

/// <summary>Autres participants à prévenir de « en train d'écrire » ; vide si l'utilisateur n'est pas dans la discussion.</summary>
public sealed record GetTypingRecipientsQuery(Guid ConversationId, Guid UserId) : IQuery<IReadOnlyList<Guid>>;
