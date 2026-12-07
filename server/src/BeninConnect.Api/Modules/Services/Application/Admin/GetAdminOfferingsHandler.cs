using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Modules.Services.Domain.Reviews;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin;

// Console des services : offres.
public sealed class GetAdminOfferingsHandler(IServicesDb db, AdminServicesReader reader) : IRequestHandler<GetAdminOfferingsQuery, PagedResult<AdminOfferingDto>>
{
    public async Task<PagedResult<AdminOfferingDto>> Handle(GetAdminOfferingsQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var query = db.Offerings.AsNoTracking();
        query = request.View switch
        {
            ModerationView.Review => query.Where(o => o.HiddenReason == HiddenReason.AlertKeyword || o.HiddenReason == HiddenReason.Reports),
            ModerationView.Hidden => query.Where(o => o.HiddenReason != HiddenReason.None),
            _ => query
        };
        if (Text.Like(request.Q) is { } q)
        {
            var pattern = SearchText.EscapeLike(q);
            query = query.Where(o => EF.Functions.ILike(o.Title, pattern, "\\") || EF.Functions.ILike(o.Description, pattern, "\\"));
        }

        var total = await query.CountAsync(ct);
        var page = await query.OrderByDescending(o => o.UpdatedAt).Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminOfferingDto>(await reader.OfferingsAsync(page, ct), total, skip);
    }
}
