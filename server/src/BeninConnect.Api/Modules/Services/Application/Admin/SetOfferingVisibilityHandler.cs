using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Admin.AdminServicesSupport;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Admin;

public sealed class SetOfferingVisibilityHandler(IServicesDb db, IAdminSession admin, ServiceReportsCloser reportsCloser, AdminServicesReader reader) : IRequestHandler<SetOfferingVisibilityCommand, AdminOfferingDto>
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
            offering.Hide(ModerationReason.Require(request.Reason));
        }

        await reportsCloser.CloseReportsAsync(ReportTarget.Offering, offering.Id, request.Visible ? "Offre réaffichée" : "Offre masquée", ct);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync(request.Visible ? "Offre de service réaffichée" : "Offre de service masquée", "ServiceOffering", offering.Id,
            $"{offering.Title}{(request.Visible ? "" : $" — {request.Reason}")}", ct);
        return (await reader.OfferingsAsync([offering], ct))[0];
    }
}
