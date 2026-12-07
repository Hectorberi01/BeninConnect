using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Queries;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs.Handlers;

public sealed class GetAdminJobOffersHandler(IJobsDb db, AdminJobOfferViews offerViews) : IRequestHandler<GetAdminJobOffersQuery, PagedResult<AdminJobOfferDto>>
{
    public async Task<PagedResult<AdminJobOfferDto>> Handle(GetAdminJobOffersQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var query = db.Offers.AsNoTracking();
        query = request.View switch
        {
            AdminOfferView.Review => query.Where(o => o.NeedsReview),
            AdminOfferView.Hidden => query.Where(o => o.Status == JobOfferStatus.Hidden),
            AdminOfferView.Reported => query.Where(o => o.ReportCount > 0),
            AdminOfferView.Visible => query.Where(o => o.Status == JobOfferStatus.Active && o.DuplicateOfId == null),
            AdminOfferView.Expired => query.Where(o => o.Status == JobOfferStatus.Expired),
            AdminOfferView.Duplicates => query.Where(o => o.DuplicateOfId != null),
            _ => query
        };
        if (Text.Like(request.Q) is { } q)
        {
            var pattern = $"%{q.Replace("\\", "\\\\").Replace("%", "\\%").Replace("_", "\\_")}%";
            query = query.Where(o => EF.Functions.ILike(o.Title, pattern, "\\") || EF.Functions.ILike(o.CompanyName ?? "", pattern, "\\"));
        }

        if (request.Source is { } source)
        {
            query = query.Where(o => o.Source == source);
        }

        var total = await query.CountAsync(ct);
        var page = await query.OrderByDescending(o => o.ImportedAt).ThenByDescending(o => o.Number).Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminJobOfferDto>(await offerViews.DescribeAsync(page, ct), total, skip);
    }
}
