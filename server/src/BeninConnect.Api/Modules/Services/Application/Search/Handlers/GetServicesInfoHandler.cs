using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed class GetServicesInfoHandler() : IRequestHandler<GetServicesInfoQuery, ServicesInfoDto>
{
    public Task<ServicesInfoDto> Handle(GetServicesInfoQuery request, CancellationToken ct) =>
        Task.FromResult(new ServicesInfoDto(ServicesLegal.Intermediation, ServicesLegal.Qualifications, ServicesLegal.Reviews, ServicesLegal.TaxNotice,
            ServicesLegal.TaxLinks.Select(l => new InfoLinkDto(l.Label, l.Url)).ToList()));
}
