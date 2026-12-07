using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Reviews;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Application.ServiceRequests.Handlers;

public sealed class CreateReviewHandler(IServicesDb db, ICurrentUser me, TimeProvider clock, ServiceRequestViews requestViews, ProviderStats providerStats) : IRequestHandler<CreateReviewCommand, ReviewDto>
{
    public async Task<ReviewDto> Handle(CreateReviewCommand r, CancellationToken ct)
    {
        var request = await db.Requests.AsNoTracking().FirstOrDefaultAsync(x => x.Id == r.RequestId && (x.ClientId == me.Id || x.ProviderUserId == me.Id), ct)
                      ?? throw new NotFoundException("Demande");
        if (await db.Reviews.AnyAsync(x => x.RequestId == request.Id, ct))
        {
            throw new ConflictException("Vous avez déjà laissé un avis pour cette prestation.");
        }

        var review = Review.Create(request, me.Id, r.Rating, r.Comment, clock.GetUtcNow());
        db.Reviews.Add(review); // ReviewPosted : le prestataire est prévenu
        await db.SaveChangesAsync(ct);
        await providerStats.RefreshRatingAsync(review.ProviderId, ct); // la note relit les avis enregistrés
        await db.SaveChangesAsync(ct);
        return await requestViews.ReviewDtoAsync(review, ct);
    }
}
