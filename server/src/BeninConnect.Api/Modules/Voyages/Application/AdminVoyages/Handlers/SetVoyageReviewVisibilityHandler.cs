using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.AdminVoyages.Handlers;

public sealed class SetVoyageReviewVisibilityHandler(IVoyagesDb db, IAdminSession admin, VoyageReportsCloser reportsCloser, AdminVoyageViews adminViews) : IRequestHandler<SetVoyageReviewVisibilityCommand, AdminVoyageReviewDto>
{
    public async Task<AdminVoyageReviewDto> Handle(SetVoyageReviewVisibilityCommand c, CancellationToken ct)
    {
        var review = await db.Reviews.FirstOrDefaultAsync(r => r.Id == c.Id, ct) ?? throw new NotFoundException("Avis");
        if (c.Visible)
        {
            review.Show();
        }
        else
        {
            review.Hide(c.Reason ?? "");
        }

        await reportsCloser.CloseReportsAsync(VoyageReportTarget.Review, review.Id, c.Visible ? "Avis rétabli" : $"Avis masqué : {review.HiddenReason}", ct);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync(c.Visible ? "Avis de voyage rétabli" : "Avis de voyage masqué", "TripReview", review.Id, review.HiddenReason ?? "", ct);
        return (await adminViews.ReviewsAsync([review], ct))[0];
    }
}
