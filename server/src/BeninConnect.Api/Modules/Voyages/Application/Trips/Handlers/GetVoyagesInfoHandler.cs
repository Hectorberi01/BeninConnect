using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class GetVoyagesInfoHandler() : IRequestHandler<GetVoyagesInfoQuery, VoyagesInfoDto>
{
    public Task<VoyagesInfoDto> Handle(GetVoyagesInfoQuery q, CancellationToken ct) =>
        Task.FromResult(new VoyagesInfoDto(VoyagesLegal.Intermediation, VoyagesLegal.TravelerResponsibility, VoyagesLegal.ProhibitedItems,
            VoyagesLegal.TravelerAdvice, VoyagesLegal.CustomsLinks.Select(l => new LinkDto(l.Label, l.Url)).ToList(), VoyageRules.MaxDaysAhead,
            VoyageRules.MinBookingKg, VoyageRules.MaxBookingKg, VoyageRules.MaxCapacityKg, VoyageRules.MaxAlertsPerMember));
}
