using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Identity.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Commands;
using BeninConnect.Modules.Identity.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.AdminMembers.Handlers;

public sealed class SuspendMemberHandler(IIdentityDb db, IAdminSession admin, TimeProvider clock, AdminMemberSupport support) : IRequestHandler<SuspendMemberCommand, AdminMemberDto>
{
    public async Task<AdminMemberDto> Handle(SuspendMemberCommand request, CancellationToken ct)
    {
        var user = await db.Users.FirstOrDefaultAsync(u => u.Id == request.Id, ct) ?? throw new NotFoundException("Membre");
        user.Suspend(request.Reason, clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Membre suspendu", "User", user.Id, $"{user.DisplayName} : {request.Reason.Trim()}", ct);
        return (await support.DescribeAsync([user], ct))[0];
    }
}
