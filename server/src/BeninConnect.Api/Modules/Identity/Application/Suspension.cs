using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Identity.Application;

/// <summary>Membre suspendu : ses jetons en cours sont refusés (vérifié à chaque requête authentifiée).</summary>
public sealed record IsMemberSuspendedQuery(Guid UserId) : IQuery<bool>;

public sealed class IsMemberSuspendedHandler(IIdentityDb db) : IRequestHandler<IsMemberSuspendedQuery, bool>
{
    public Task<bool> Handle(IsMemberSuspendedQuery request, CancellationToken ct) =>
        db.Users.AsNoTracking().AnyAsync(u => u.Id == request.UserId && u.IsSuspended, ct);
}
