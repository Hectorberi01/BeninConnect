using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Modules.Services.Domain.Reviews;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin.AdminProviders;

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
