using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Search;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Modules.Services.Domain.Reviews;
using BeninConnect.Shared.Application.Common;

namespace BeninConnect.Modules.Services.Application.ServiceRequests;

/// <summary>Demandes et avis vus par le membre connecté.</summary>
public sealed class ServiceRequestViews(IServicesDb db, IMemberDirectory memberDirectory, ICurrentUser me, TimeProvider clock)
{
    public async Task<string> NameAsync(Guid userId, CancellationToken ct) =>
        (await memberDirectory.GetNamesAsync([userId], ct)).GetValueOrDefault(userId) ?? "Un membre";

    public async Task<string> ProviderNameAsync(Guid providerId, CancellationToken ct) =>
        await db.Providers.Where(p => p.Id == providerId).Select(p => p.DisplayName).FirstOrDefaultAsync(ct) ?? "Le prestataire";

    public async Task<ReviewDto> ReviewDtoAsync(Review r, CancellationToken ct) =>
        new(r.Id, r.AuthorId, ServiceCatalogQueries.ShortName(await NameAsync(r.AuthorId, ct)), r.Rating, r.Comment, r.CreatedAt, r.UpdatedAt,
            r.ProviderReply, r.RepliedAt, true, r.AuthorId == me.Id && clock.GetUtcNow() <= r.CreatedAt.AddDays(ServiceRules.ReviewEditDays));

    public async Task<List<RequestDto>> DescribeAsync(IReadOnlyList<ServiceRequest> requests, CancellationToken ct)
    {
        var offeringIds = requests.Select(x => x.OfferingId).Distinct().ToList();
        var providerIds = requests.Select(x => x.ProviderId).Distinct().ToList();
        var requestIds = requests.Select(x => x.Id).ToList();
        var titles = await db.Offerings.AsNoTracking().Where(o => offeringIds.Contains(o.Id)).ToDictionaryAsync(o => o.Id, o => o.Title, ct);
        var providers = await db.Providers.AsNoTracking().Where(p => providerIds.Contains(p.Id)).ToDictionaryAsync(p => p.Id, ct);
        var reviews = await db.Reviews.AsNoTracking().Where(x => requestIds.Contains(x.RequestId)).ToDictionaryAsync(x => x.RequestId, x => x.Id, ct);
        var names = await memberDirectory.GetNamesAsync(requests.Select(x => x.ClientId).Distinct(), ct);
        return requests.Select(x =>
        {
            var provider = providers.GetValueOrDefault(x.ProviderId);
            var isProvider = x.ProviderUserId == me.Id;
            var phoneVisible = provider?.Phone is not null && (isProvider || provider.PhoneIsPublic || x.Status is RequestStatus.Accepted or RequestStatus.Completed);
            var reviewId = reviews.TryGetValue(x.Id, out var rid) ? rid : (Guid?)null;
            return new RequestDto(x.Id, x.Status, x.OfferingId, titles.GetValueOrDefault(x.OfferingId) ?? "Offre supprimée", x.ProviderId,
                provider?.DisplayName ?? "Prestataire", provider?.PhotoPath, x.ClientId, names.GetValueOrDefault(x.ClientId) ?? "Membre", x.Message,
                x.PreferredDate, x.City, x.ConversationId, x.DeclineReason, x.CreatedAt, x.ViewedAt, x.RespondedAt, x.CompletedAt,
                phoneVisible ? provider!.Phone : null, isProvider, !isProvider && x.Status == RequestStatus.Completed && reviewId is null, reviewId);
        }).ToList();
    }
}
