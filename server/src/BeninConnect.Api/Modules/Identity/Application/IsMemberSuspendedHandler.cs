using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Identity.Application;

public sealed class IsMemberSuspendedHandler(IIdentityDb db) : IRequestHandler<IsMemberSuspendedQuery, bool>
{
    public Task<bool> Handle(IsMemberSuspendedQuery request, CancellationToken ct) =>
        db.Users.AsNoTracking().AnyAsync(u => u.Id == request.UserId && u.IsSuspended, ct);
}
