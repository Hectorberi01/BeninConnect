using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Editorial.Application.Abstractions;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Modules.Editorial.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial.Handlers;

public sealed class GetCandidatesHandler(IEditorialDb db, CandidateViews candidateViews) : IRequestHandler<GetCandidatesQuery, PagedResult<CandidateDto>>
{
    public async Task<PagedResult<CandidateDto>> Handle(GetCandidatesQuery request, CancellationToken ct)
    {
        var (skip, take) = Text.Page(request.Skip, request.Take);
        var query = db.Candidates.AsNoTracking();
        if (request.Status is { } status)
        {
            query = query.Where(c => c.Status == status);
        }

        // À valider : les plus anciens d'abord ; programmés : par heure ; le reste : les plus récents d'abord
        query = request.Status switch
        {
            CandidateStatus.Drafted or CandidateStatus.Collected => query.OrderBy(c => c.CollectedAt),
            CandidateStatus.Approved => query.OrderBy(c => c.ScheduledAt),
            CandidateStatus.Published => query.OrderByDescending(c => c.PublishedAt),
            _ => query.OrderByDescending(c => c.CollectedAt)
        };

        var total = await query.CountAsync(ct);
        var page = await query.Skip(skip).Take(take).ToListAsync(ct);
        return new PagedResult<CandidateDto>(await candidateViews.DescribeAsync(page, ct), total, skip);
    }
}
