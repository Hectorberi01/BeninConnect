using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

public sealed class EditReviewHandler(IServicesDb db, ICurrentUser me, TimeProvider clock, ServiceRequestViews requestViews, ProviderStats providerStats) : IRequestHandler<EditReviewCommand, ReviewDto>
{
    public async Task<ReviewDto> Handle(EditReviewCommand r, CancellationToken ct)
    {
        var review = await db.Reviews.FirstOrDefaultAsync(x => x.Id == r.Id, ct) ?? throw new NotFoundException("Avis");
        review.Edit(me.Id, r.Rating, r.Comment, clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        await providerStats.RefreshRatingAsync(review.ProviderId, ct);
        await db.SaveChangesAsync(ct);
        return await requestViews.ReviewDtoAsync(review, ct);
    }
}
