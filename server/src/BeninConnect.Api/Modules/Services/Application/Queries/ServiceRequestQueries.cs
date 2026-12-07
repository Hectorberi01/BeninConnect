using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed record GetServiceRequestsQuery(RequestRole Role) : IQuery<IReadOnlyList<RequestDto>>;

/// <summary>Ouverte par le prestataire : passe en « vue ».</summary>
public sealed record GetServiceRequestQuery(Guid Id) : IQuery<RequestDto>;
