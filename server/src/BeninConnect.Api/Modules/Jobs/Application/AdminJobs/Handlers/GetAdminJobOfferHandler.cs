using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs.Handlers;

public sealed class GetAdminJobOfferHandler(IJobsDb db, AdminJobOfferViews offerViews) : IRequestHandler<GetAdminJobOfferQuery, AdminJobOfferDetailDto>
{
    public async Task<AdminJobOfferDetailDto> Handle(GetAdminJobOfferQuery request, CancellationToken ct)
    {
        var offer = await db.Offers.AsNoTracking().FirstOrDefaultAsync(o => o.Id == request.Id, ct) ?? throw new NotFoundException("Offre");
        var original = offer.DuplicateOfId is { } id ? await db.Offers.AsNoTracking().FirstOrDefaultAsync(o => o.Id == id, ct) : null;
        return new AdminJobOfferDetailDto((await offerViews.DescribeAsync([offer], ct))[0], offer.Description, offer.WorkingTime, offer.SalaryLabel,
            offer.SectorLabel, offer.CompanyLogoUrl, offer.DuplicateOfId, original?.Title, original?.SourceLabel);
    }
}
