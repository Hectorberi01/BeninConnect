using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Editorial.Application.Queries;

public sealed record GetEditorialOverviewQuery : IQuery<EditorialOverviewDto>;

public sealed record GetCandidatesQuery(CandidateStatus? Status, int Skip = 0, int Take = 25) : IQuery<PagedResult<CandidateDto>>;
