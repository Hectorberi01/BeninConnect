using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.Commands;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs.Handlers;

public sealed class HideJobOfferHandler(JobOfferDecisions offerDecisions) : IRequestHandler<HideJobOfferCommand, AdminJobOfferDto>
{
    public Task<AdminJobOfferDto> Handle(HideJobOfferCommand request, CancellationToken ct) =>
        offerDecisions.DecideAsync(request.Id, o => o.Hide(HiddenReason.Admin), "Offre d'emploi masquée définitivement", ct);
}
