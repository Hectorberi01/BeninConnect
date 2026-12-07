using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

// Console des services : avis.
public sealed class GetAdminReviewsHandler(IServicesDb db, AdminServicesReader reader) : IRequestHandler<GetAdminReviewsQuery, PagedResult<AdminReviewDto>>
{
    public async Task<PagedResult<AdminReviewDto>> Handle(GetAdminReviewsQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var query = db.Reviews.AsNoTracking();
        query = request.View switch
        {
            ModerationView.Review => query.Where(r => r.HiddenReason == HiddenReason.Reports || (r.ReportCount > 0 && r.Status == ReviewStatus.Published)),
            ModerationView.Hidden => query.Where(r => r.Status == ReviewStatus.Hidden),
            _ => query
        };
        var total = await query.CountAsync(ct);
        var page = await query.OrderByDescending(r => r.CreatedAt).Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminReviewDto>(await reader.ReviewsAsync(page, ct), total, skip);
    }
}
