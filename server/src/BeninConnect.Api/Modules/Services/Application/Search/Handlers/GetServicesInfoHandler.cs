using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Search.Handlers;

public sealed class GetServicesInfoHandler() : IRequestHandler<GetServicesInfoQuery, ServicesInfoDto>
{
    public Task<ServicesInfoDto> Handle(GetServicesInfoQuery request, CancellationToken ct) =>
        Task.FromResult(new ServicesInfoDto(ServicesLegal.Intermediation, ServicesLegal.Qualifications, ServicesLegal.Reviews, ServicesLegal.TaxNotice,
            ServicesLegal.TaxLinks.Select(l => new InfoLinkDto(l.Label, l.Url)).ToList()));
}
