using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

public sealed class ReplyReviewHandler(IServicesDb db, ICurrentUser me, TimeProvider clock, ServiceRequestViews requestViews) : IRequestHandler<ReplyReviewCommand, ReviewDto>
{
    public async Task<ReviewDto> Handle(ReplyReviewCommand r, CancellationToken ct)
    {
        var review = await db.Reviews.FirstOrDefaultAsync(x => x.Id == r.Id, ct) ?? throw new NotFoundException("Avis");
        if (!await db.Providers.AnyAsync(p => p.Id == review.ProviderId && p.UserId == me.Id, ct))
        {
            throw new ForbiddenException("Seul le prestataire concerné peut répondre à cet avis.");
        }

        review.Reply(r.Reply, clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        return await requestViews.ReviewDtoAsync(review, ct);
    }
}
