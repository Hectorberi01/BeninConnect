using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Dtos;
using BeninConnect.Modules.Identity.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.AdminMembers.Handlers;

public sealed class GetAdminMemberHandler(IIdentityDb db, MemberActivityReader activityReader, AdminMemberSupport support) : IRequestHandler<GetAdminMemberQuery, AdminMemberDetailDto>
{
    public async Task<AdminMemberDetailDto> Handle(GetAdminMemberQuery request, CancellationToken ct)
    {
        var user = await db.Users
            .AsNoTracking()
            .FirstOrDefaultAsync(u => u.Id == request.Id, ct) ?? throw new NotFoundException("Membre");
        var member = (await support.DescribeAsync([user], ct))[0];
        var activity = await activityReader.ReadAsync(user.Id, ct);
        var reporterIds = activity.ReportsAbout.Select(r => r.ReporterId).Distinct().ToList();
        var reporters = await db.Users.AsNoTracking().Where(u => reporterIds.Contains(u.Id))
            .ToDictionaryAsync(
                u => u.Id, 
                u => u.FirstName + " " + u.LastName,
                ct);

        return new AdminMemberDetailDto(
            member, 
            user.Profession, 
            user.Bio, 
            activity.Memberships.Select(m => m.Name).ToList(), 
            activity.RecentPosts,
            user.OriginCity, 
            user.Interests.ToList(), 
            user.CoverImage, 
            user.SuspendedAt,
            activity.Memberships,
            activity.Events,
            activity.Messaging,
            activity.ReportsAbout
                .Select(r => new AdminMemberReportDto(
                    r.Id, 
                    reporters.GetValueOrDefault(r.ReporterId, "Compte supprimé"), 
                    r.Reason, 
                    r.Status, 
                    r.Details, 
                    r.CreatedAt))
                .ToList(),
            activity.ReportsFiled,
            await db.Blocks.CountAsync(b => b.BlockerId == user.Id, ct),
            await db.Blocks.CountAsync(b => b.BlockedId == user.Id, ct),
            activity.Devices);
    }
}
