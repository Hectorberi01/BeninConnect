using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Jobs.Application;

public sealed class ShowJobOfferHandler(TimeProvider clock, JobOfferDecisions offerDecisions) : IRequestHandler<ShowJobOfferCommand, AdminJobOfferDto>
{
    public Task<AdminJobOfferDto> Handle(ShowJobOfferCommand request, CancellationToken ct) =>
        offerDecisions.DecideAsync(request.Id, o => o.Show(clock.GetUtcNow()), "Offre d'emploi réaffichée", ct);
}
