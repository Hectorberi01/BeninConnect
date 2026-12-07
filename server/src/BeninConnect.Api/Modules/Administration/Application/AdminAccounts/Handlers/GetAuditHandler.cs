using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Administration.Application.AdminSessions;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Modules.Administration.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.AdminAccounts.Handlers;

public sealed class GetAuditHandler(IAdministrationDb db) : IRequestHandler<GetAuditQuery, PagedResult<AuditEntryDto>>
{
    public async Task<PagedResult<AuditEntryDto>> Handle(GetAuditQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var entries = db.AuditEntries.AsNoTracking();
        if (request.TargetId is { } target)
        {
            entries = entries.Where(e => e.TargetId == target);
        }

        if (Text.Like(request.Search) is { } q)
        {
            entries = entries.Where(e => e.Action.ToLower().Contains(q) || e.AdminName.ToLower().Contains(q) || e.Details.ToLower().Contains(q));
        }

        var total = await entries.CountAsync(ct);
        var items = await entries.OrderByDescending(e => e.At).Skip(skip).Take(take)
            .Select(e => new AuditEntryDto(e.Id, e.AdminName, e.Action, e.TargetType, e.TargetId, e.Details, e.At)).ToListAsync(ct);
        return new PagedResult<AuditEntryDto>(items, total, skip);
    }
}
