using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Notifications.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Notifications.Application.Dtos;
using BeninConnect.Modules.Notifications.Application.Notifications;
using BeninConnect.Modules.Notifications.Application.Push;
using BeninConnect.Modules.Notifications.Domain.Notifications;

namespace BeninConnect.Modules.Notifications.Application;

/// <summary>Envoi par vagues des notifications à tous les membres.</summary>
public sealed class Broadcasts(INotificationsDb db, IMemberDirectory memberDirectory, IPushQueue push, TimeProvider clock)
{
    private static readonly TimeZoneInfo Paris = FindParis();

    /// <summary>Minuit, heure de Paris, en UTC.</summary>
    public static DateTimeOffset StartOfDay(DateTimeOffset now)
    {
        var local = TimeZoneInfo.ConvertTime(now, Paris);
        return new DateTimeOffset(local.Date, local.Offset).ToUniversalTime();
    }

    /// <summary>Une vague : au plus waveSize membres, toutes diffusions confondues.</summary>
    public async Task<int> SendWaveAsync(int waveSize, CancellationToken ct)
    {
        var sent = 0;
        var pending = await db.Broadcasts.Where(b => b.CompletedAt == null).OrderBy(b => b.CreatedAt).ToListAsync(ct);
        foreach (var broadcast in pending)
        {
            while (sent < waveSize)
            {
                var take = Math.Min(500, waveSize - sent);
                var ids = await memberDirectory.GetActiveMemberIdsAsync(broadcast.LastUserId, take, ct);
                var now = clock.GetUtcNow();
                var created = ids.Select(id => Notification.Create(Guid.NewGuid(), id, broadcast.Category, broadcast.Title, broadcast.Body, now,
                    broadcast.Target, broadcast.TargetId)).ToList();
                db.Notifications.AddRange(created);
                broadcast.Advance(ids, ids.Count < take, now);
                await db.SaveChangesAsync(ct);

                if (broadcast.SendPush)
                {
                    foreach (var n in created)
                    {
                        push.Enqueue(new PushRequest(n.Id, n.UserId, n.Category, n.Title, n.Body, n.Target, n.TargetId));
                    }
                }

                sent += ids.Count;
                if (broadcast.CompletedAt is not null)
                {
                    break;
                }
            }

            if (sent >= waveSize)
            {
                break;
            }
        }

        return sent;
    }

    private static TimeZoneInfo FindParis()
    {
        try
        {
            return TimeZoneInfo.FindSystemTimeZoneById("Europe/Paris");
        }
        catch (TimeZoneNotFoundException)
        {
            return TimeZoneInfo.Utc;
        }
    }
}
