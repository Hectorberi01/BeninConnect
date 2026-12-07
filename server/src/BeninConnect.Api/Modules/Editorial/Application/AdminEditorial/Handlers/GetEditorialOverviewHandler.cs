using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Editorial.Application.Abstractions;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Modules.Editorial.Application.Queries;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial.Handlers;

public sealed class GetEditorialOverviewHandler(IEditorialDb db, EditorialPublisher publisher, ILlmClient llm, EditorialSettings settings) : IRequestHandler<GetEditorialOverviewQuery, EditorialOverviewDto>
{
    public async Task<EditorialOverviewDto> Handle(GetEditorialOverviewQuery request, CancellationToken ct)
    {
        var counts = await db.Candidates.GroupBy(c => c.Status).Select(g => new { g.Key, Count = g.Count() }).ToListAsync(ct);
        var sources = await db.Sources.AsNoTracking().OrderBy(s => s.Name).ToListAsync(ct);
        return new EditorialOverviewDto(
            settings.Enabled, llm.IsConfigured, llm.Model, await publisher.OfficialAccountAsync(ct), settings.OfficialName, FeedLimits.PostMaxLength,
            Enum.GetValues<CandidateStatus>().Select(s => new LabelCount(s.ToString(), counts.FirstOrDefault(c => c.Key == s)?.Count ?? 0)).ToList(),
            sources.Select(EditorialMapping.ToDto).ToList());
    }
}
