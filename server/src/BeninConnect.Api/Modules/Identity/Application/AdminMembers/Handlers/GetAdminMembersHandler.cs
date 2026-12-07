using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Identity.Application.Abstractions;
using BeninConnect.Modules.Identity.Application.Dtos;
using BeninConnect.Modules.Identity.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Identity.Application.AdminMembers.Handlers;

public sealed class GetAdminMembersHandler(IIdentityDb db, AdminMemberSupport support) : IRequestHandler<GetAdminMembersQuery, PagedResult<AdminMemberDto>>
{
    public async Task<PagedResult<AdminMemberDto>> Handle(GetAdminMembersQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var users = db.Users.AsNoTracking();
        
        if (Text.Like(request.Search) is { } q)
        {
            users = users.Where(u => (u.FirstName + " " + u.LastName)
                .ToLower()
                .Contains(q) || u.Email.Contains(q) || u.City.ToLower().Contains(q));
        }

        users = request.Status switch
        {
            "active" => users.Where(u => !u.IsSuspended && u.IsEmailVerified),
            "suspended" => users.Where(u => u.IsSuspended),
            "unverified" => users.Where(u => !u.IsEmailVerified),
            _ => users
        };

        var total = await users.CountAsync(ct);
        var page = await users
            .OrderByDescending(u => u.JoinedAt)
            .Skip(skip)
            .Take(take)
            .ToListAsync(ct);
        
        return new PagedResult<AdminMemberDto>(await support.DescribeAsync(page, ct), total, skip);
    }
}
