using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Modules.Services.Domain.Reviews;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin;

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
