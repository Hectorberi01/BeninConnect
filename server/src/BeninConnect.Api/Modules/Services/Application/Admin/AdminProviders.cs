using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

// Console des services : prestataires.

public sealed class GetAdminProvidersHandler(IServicesDb db, AdminServicesReader reader) : IRequestHandler<GetAdminProvidersQuery, PagedResult<AdminProviderDto>>
{
    public async Task<PagedResult<AdminProviderDto>> Handle(GetAdminProvidersQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var query = db.Providers.AsNoTracking();
        query = request.View switch
        {
            ProviderView.Review => query.Where(p => p.Status == ProviderStatus.PendingReview || p.HiddenReason == HiddenReason.AlertKeyword || p.HiddenReason == HiddenReason.Reports),
            ProviderView.Pending => query.Where(p => p.Status == ProviderStatus.PendingReview),
            ProviderView.Active => query.Where(p => p.Status == ProviderStatus.Active && p.HiddenReason == HiddenReason.None),
            ProviderView.Hidden => query.Where(p => p.HiddenReason != HiddenReason.None),
            ProviderView.Suspended => query.Where(p => p.Status == ProviderStatus.Suspended),
            ProviderView.Draft => query.Where(p => p.Status == ProviderStatus.Draft),
            _ => query
        };
        if (Text.Like(request.Q) is { } q)
        {
            var pattern = SearchText.EscapeLike(q);
            query = query.Where(p => EF.Functions.ILike(p.DisplayName, pattern, "\\") || EF.Functions.ILike(p.City, pattern, "\\"));
        }

        var total = await query.CountAsync(ct);
        // À valider : les plus anciens envois d'abord
        var ordered = request.View is ProviderView.Review or ProviderView.Pending
            ? query.OrderBy(p => p.SubmittedAt ?? p.UpdatedAt)
            : query.OrderByDescending(p => p.UpdatedAt);
        var page = await ordered.Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminProviderDto>(await reader.ProvidersAsync(page, ct), total, skip);
    }
}

public sealed class GetAdminProviderHandler(AdminProviderStore providerStore, AdminServicesReader reader) : IRequestHandler<GetAdminProviderQuery, AdminProviderDetailDto>
{
    public async Task<AdminProviderDetailDto> Handle(GetAdminProviderQuery request, CancellationToken ct) =>
        await reader.DetailAsync(await providerStore.ProviderAsync(request.Id, ct), ct);
}

public sealed class ApproveProviderHandler(TimeProvider clock, ProviderDecisions providerDecisions, ServicesNotifier servicesNotifier) : IRequestHandler<ApproveProviderCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(ApproveProviderCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.Approve(clock.GetUtcNow()), "Profil prestataire validé", p =>
            servicesNotifier.NotifyAsync(p.UserId, "Votre profil prestataire est en ligne",
                "Les membres peuvent maintenant vous trouver et vous contacter.", null, ct), ct);
}

public sealed class RejectProviderHandler(ProviderDecisions providerDecisions, ServicesNotifier servicesNotifier) : IRequestHandler<RejectProviderCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(RejectProviderCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.Reject(request.Reason), $"Profil prestataire refusé : {request.Reason}", p =>
            servicesNotifier.NotifyAsync(p.UserId, "Votre profil prestataire doit être corrigé", request.Reason, null, ct), ct);
}

public sealed class SuspendProviderHandler(ProviderDecisions providerDecisions, ServicesNotifier servicesNotifier) : IRequestHandler<SuspendProviderCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(SuspendProviderCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.Suspend(request.Reason), $"Prestataire suspendu : {request.Reason}", p =>
            servicesNotifier.NotifyAsync(p.UserId, "Votre profil prestataire est suspendu", request.Reason, null, ct), ct);
}

public sealed class ReinstateProviderHandler(ProviderDecisions providerDecisions) : IRequestHandler<ReinstateProviderCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(ReinstateProviderCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.Reinstate(), "Prestataire rétabli", _ => Task.CompletedTask, ct);
}

public sealed class RevokeVerificationHandler(ProviderDecisions providerDecisions) : IRequestHandler<RevokeVerificationCommand, AdminProviderDetailDto>
{
    public Task<AdminProviderDetailDto> Handle(RevokeVerificationCommand request, CancellationToken ct) =>
        providerDecisions.DecideProviderAsync(request.Id, p => p.RevokeVerification(), "Vérification du prestataire retirée", _ => Task.CompletedTask, ct);
}

public sealed class DeleteProviderHandler(IServicesDb db, IEventBus bus, IAdminSession admin, ServicesNotifier servicesNotifier, ProviderRemoval providerRemoval) : IRequestHandler<DeleteProviderCommand, bool>
{
    public async Task<bool> Handle(DeleteProviderCommand request, CancellationToken ct)
    {
        var reason = ModerationReason.Require(request.Reason);
        var provider = await db.Providers.AsNoTracking().FirstOrDefaultAsync(p => p.Id == request.Id, ct) ?? throw new NotFoundException("Prestataire");
        // Clients ayant une demande en cours : prévenus avant l'effacement
        var clients = await db.Requests.Where(r => r.ProviderId == provider.Id
                && (r.Status == RequestStatus.Sent || r.Status == RequestStatus.Viewed || r.Status == RequestStatus.Accepted))
            .Select(r => r.ClientId).Distinct().ToListAsync(ct);
        var (images, files) = await providerRemoval.DeleteProviderAsync(provider, ct);
        await admin.LogAsync("Prestataire supprimé", "ProviderProfile", provider.Id, $"{provider.DisplayName} : {reason}", ct);
        await servicesNotifier.NotifyAsync(provider.UserId, "Votre profil prestataire a été supprimé", reason, null, ct);
        foreach (var client in clients)
        {
            await servicesNotifier.NotifyAsync(client, "Demande de service annulée",
                $"Le prestataire {provider.DisplayName} n'est plus disponible sur BeninConnect.", null, ct);
        }

        if (images.Count > 0)
        {
            await bus.PublishAsync(new ImagesReleased(images), ct);
        }

        if (files.Count > 0)
        {
            await bus.PublishAsync(new AttachmentsReleased(files), ct);
        }

        return true;
    }
}
