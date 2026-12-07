using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Contracts.Events;
using BeninConnect.Modules.Media.Contracts.Events;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Identity.Application;

/// <summary>Suppression d'un compte et de ses données dans tous les modules (MemberDeleted).</summary>
public sealed class AccountRemoval(IIdentityDb db, IEventBus bus)
{
    public async Task RemoveAsync(Domain.User user, CancellationToken ct)
    {
        var images = new[] { user.AvatarImage, user.CoverImage }.OfType<string>().ToList();
        db.Users.Remove(user);
        db.Blocks.RemoveRange(await db.Blocks.Where(b => b.BlockerId == user.Id || b.BlockedId == user.Id).ToListAsync(ct));
        // Les autres modules effacent publications, messages, adhésions, notifications...
        await bus.PublishAsync(new MemberDeleted(user.Id), ct);
        if (images.Count > 0)
        {
            await bus.PublishAsync(new ImagesReleased(images), ct);
        }

        await db.SaveChangesAsync(ct);
    }
}
