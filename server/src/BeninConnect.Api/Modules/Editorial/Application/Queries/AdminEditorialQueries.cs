using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Editorial.Application;

public sealed record GetEditorialOverviewQuery : IQuery<EditorialOverviewDto>;

public sealed record GetCandidatesQuery(CandidateStatus? Status, int Skip = 0, int Take = 25) : IQuery<PagedResult<CandidateDto>>;
