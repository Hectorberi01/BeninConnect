using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Application.ServiceRequests;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Queries;

public sealed record GetServiceRequestsQuery(RequestRole Role) : IQuery<IReadOnlyList<RequestDto>>;

/// <summary>Ouverte par le prestataire : passe en « vue ».</summary>
public sealed record GetServiceRequestQuery(Guid Id) : IQuery<RequestDto>;
