namespace BeninConnect.Modules.Messaging.Application.Conversations;

/// <summary>Membres connectés au temps réel (une ou plusieurs connexions) et dernière déconnexion.</summary>
public interface IPresence
{
    bool IsOnline(Guid userId);

    DateTimeOffset? LastSeen(Guid userId);
}
