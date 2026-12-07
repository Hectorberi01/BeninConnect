using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Application;

/// <summary>Autres participants à prévenir de « en train d'écrire » ; vide si l'utilisateur n'est pas dans la discussion.</summary>
public sealed record GetTypingRecipientsQuery(Guid ConversationId, Guid UserId) : IQuery<IReadOnlyList<Guid>>;
