using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Trips.Handlers;

public sealed class GetVoyagesInfoHandler() : IRequestHandler<GetVoyagesInfoQuery, VoyagesInfoDto>
{
    public Task<VoyagesInfoDto> Handle(GetVoyagesInfoQuery q, CancellationToken ct) =>
        Task.FromResult(new VoyagesInfoDto(VoyagesLegal.Intermediation, VoyagesLegal.TravelerResponsibility, VoyagesLegal.ProhibitedItems,
            VoyagesLegal.TravelerAdvice, VoyagesLegal.CustomsLinks.Select(l => new LinkDto(l.Label, l.Url)).ToList(), VoyageRules.MaxDaysAhead,
            VoyageRules.MinBookingKg, VoyageRules.MaxBookingKg, VoyageRules.MaxCapacityKg, VoyageRules.MaxAlertsPerMember));
}
