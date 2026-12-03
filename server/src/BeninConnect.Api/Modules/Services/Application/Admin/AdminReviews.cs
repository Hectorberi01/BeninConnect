using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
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

/// <summary>Masquage d'un avis : motif obligatoire, conservé avec l'avis (jamais de suppression).</summary>
public sealed class SetReviewVisibilityHandler(IServicesDb db, IAdminSession admin, ServiceReportsCloser reportsCloser, AdminServicesReader reader, ProviderStats providerStats) : IRequestHandler<SetReviewVisibilityCommand, AdminReviewDto>
{
    public async Task<AdminReviewDto> Handle(SetReviewVisibilityCommand request, CancellationToken ct)
    {
        var review = await db.Reviews.FirstOrDefaultAsync(r => r.Id == request.Id, ct) ?? throw new NotFoundException("Avis");
        if (request.Visible)
        {
            review.Show();
        }
        else
        {
            review.Hide(request.Reason ?? string.Empty);
        }

        await reportsCloser.CloseReportsAsync(ReportTarget.Review, review.Id, request.Visible ? "Avis maintenu" : "Avis masqué", ct);
        await db.SaveChangesAsync(ct);
        await providerStats.RefreshRatingAsync(review.ProviderId, ct);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync(request.Visible ? "Avis de service réaffiché" : "Avis de service masqué", "ServiceReview", review.Id,
            $"{review.Rating}/5{(request.Visible ? "" : $" — {review.ModerationNote}")}", ct);
        return (await reader.ReviewsAsync([review], ct))[0];
    }
}
