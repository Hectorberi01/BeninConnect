using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Jobs.Application;

public sealed class HideJobOfferHandler(JobOfferDecisions offerDecisions) : IRequestHandler<HideJobOfferCommand, AdminJobOfferDto>
{
    public Task<AdminJobOfferDto> Handle(HideJobOfferCommand request, CancellationToken ct) =>
        offerDecisions.DecideAsync(request.Id, o => o.Hide(HiddenReason.Admin), "Offre d'emploi masquée définitivement", ct);
}
