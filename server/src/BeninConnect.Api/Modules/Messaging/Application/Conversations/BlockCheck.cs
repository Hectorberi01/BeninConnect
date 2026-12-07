using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Messaging.Application.Conversations;

/// <summary>Refus d'échanger avec un membre bloqué (dans un sens ou dans l'autre).</summary>
public sealed class BlockCheck(IMemberRelations memberRelations, ICurrentUser me)
{
    public async Task EnsureNotBlockedAsync(IEnumerable<Guid> participants, CancellationToken ct)
    {
        var blocked = await memberRelations.GetBlockedRelationsAsync(me.Id, ct);
        if (participants.Any(blocked.Contains))
        {
            throw new DomainException("Vous ne pouvez plus échanger de messages avec ce membre.");
        }
    }
}
