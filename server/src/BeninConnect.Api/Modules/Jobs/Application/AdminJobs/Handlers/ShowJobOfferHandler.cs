using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.Commands;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs.Handlers;

public sealed class ShowJobOfferHandler(TimeProvider clock, JobOfferDecisions offerDecisions) : IRequestHandler<ShowJobOfferCommand, AdminJobOfferDto>
{
    public Task<AdminJobOfferDto> Handle(ShowJobOfferCommand request, CancellationToken ct) =>
        offerDecisions.DecideAsync(request.Id, o => o.Show(clock.GetUtcNow()), "Offre d'emploi réaffichée", ct);
}
