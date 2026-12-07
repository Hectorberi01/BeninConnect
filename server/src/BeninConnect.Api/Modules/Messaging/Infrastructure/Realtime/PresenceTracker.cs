using BeninConnect.Modules.Messaging.Application;
using BeninConnect.Modules.Messaging.Application.Conversations;

namespace BeninConnect.Modules.Messaging.Infrastructure.Realtime;

/// <summary>Présence en mémoire (une seule instance de l'API) : nombre de connexions et dernière déconnexion par membre.</summary>
public sealed class PresenceTracker(TimeProvider clock) : IPresence
{
    private readonly System.Collections.Concurrent.ConcurrentDictionary<Guid, int> _connections = new();
    private readonly System.Collections.Concurrent.ConcurrentDictionary<Guid, DateTimeOffset> _lastSeen = new();

    public void Connected(Guid userId) => _connections.AddOrUpdate(userId, 1, (_, n) => n + 1);

    public void Disconnected(Guid userId)
    {
        if (_connections.AddOrUpdate(userId, 0, (_, n) => Math.Max(0, n - 1)) == 0)
        {
            _connections.TryRemove(new KeyValuePair<Guid, int>(userId, 0));
        }

        _lastSeen[userId] = clock.GetUtcNow();
    }

    public bool IsOnline(Guid userId) => _connections.TryGetValue(userId, out var n) && n > 0;

    public DateTimeOffset? LastSeen(Guid userId) => _lastSeen.TryGetValue(userId, out var at) ? at : null;
}
