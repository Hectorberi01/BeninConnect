using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Application.ServiceRequests;

/// <summary>Refus de signaler son propre contenu.</summary>
public sealed class OwnContentCheck(ICurrentUser me)
{
    public void NotOwn(Guid ownerId)
    {
        if (ownerId == me.Id)
        {
            throw new DomainException("Vous ne pouvez pas signaler votre propre contenu.");
        }
    }
}
