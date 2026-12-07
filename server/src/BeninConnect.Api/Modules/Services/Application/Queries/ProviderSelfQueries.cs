using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Queries;

public sealed record GetMyProviderQuery : IQuery<MeDto>;
