using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Services.Application;

// Console des services : offres.

public sealed class GetAdminOfferingsHandler(IServicesDb db, AdminServicesReader reader) : IRequestHandler<GetAdminOfferingsQuery, PagedResult<AdminOfferingDto>>
{
    public async Task<PagedResult<AdminOfferingDto>> Handle(GetAdminOfferingsQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var query = db.Offerings.AsNoTracking();
        query = request.View switch
        {
            ModerationView.Review => query.Where(o => o.HiddenReason == HiddenReason.AlertKeyword || o.HiddenReason == HiddenReason.Reports),
            ModerationView.Hidden => query.Where(o => o.HiddenReason != HiddenReason.None),
            _ => query
        };
        if (Text.Like(request.Q) is { } q)
        {
            var pattern = ServicesData.EscapeLike(q);
            query = query.Where(o => EF.Functions.ILike(o.Title, pattern, "\\") || EF.Functions.ILike(o.Description, pattern, "\\"));
        }

        var total = await query.CountAsync(ct);
        var page = await query.OrderByDescending(o => o.UpdatedAt).Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<AdminOfferingDto>(await reader.OfferingsAsync(page, ct), total, skip);
    }
}

public sealed class SetOfferingVisibilityHandler(IServicesDb db, IAdminSession admin, ServicesModeration moderation, AdminServicesReader reader) : IRequestHandler<SetOfferingVisibilityCommand, AdminOfferingDto>
{
    public async Task<AdminOfferingDto> Handle(SetOfferingVisibilityCommand request, CancellationToken ct)
    {
        var offering = await db.Offerings.FirstOrDefaultAsync(o => o.Id == request.Id, ct) ?? throw new NotFoundException("Offre");
        if (request.Visible)
        {
            offering.Show();
        }
        else
        {
            offering.Hide(ServicesModeration.RequireReason(request.Reason));
        }

        await moderation.CloseReportsAsync(ReportTarget.Offering, offering.Id, request.Visible ? "Offre réaffichée" : "Offre masquée", ct);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync(request.Visible ? "Offre de service réaffichée" : "Offre de service masquée", "ServiceOffering", offering.Id,
            $"{offering.Title}{(request.Visible ? "" : $" — {request.Reason}")}", ct);
        return (await reader.OfferingsAsync([offering], ct))[0];
    }
}
