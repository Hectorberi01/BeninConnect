using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Modules.Communities.Contracts.Dtos;
using BeninConnect.Modules.Editorial.Application.Abstractions;
using BeninConnect.Modules.Editorial.Application.Dtos;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial;

/// <summary>Contenus vus par la console (nom de la communauté cible).</summary>
public sealed class CandidateViews(ICommunityDirectory communityDirectory)
{
    public async Task<List<CandidateDto>> DescribeAsync(IReadOnlyList<ContentCandidate> items, CancellationToken ct)
    {
        var ids = items
            .Where(c => c.TargetCommunityId is not null)
            .Select(c => c.TargetCommunityId!.Value)
            .Distinct()
            .ToList();
        var names = ids.Count > 0 ? await communityDirectory.GetInfosAsync(ids, ct) : new Dictionary<Guid, CommunityInfo>();
        return items.Select(c => new CandidateDto(
            c.Id, 
            c.Status, 
            c.IsManual, 
            c.SourceName, 
            c.SourceUrl, 
            c.SourceTitle, 
            c.SourceExcerpt, 
            c.DraftContent,
            c.TargetCommunityId, 
            c.TargetCommunityId is { } t && names.TryGetValue(t, out var info) ? info.Name : null,
            c.Images,
            c.CollectedAt, 
            c.ScheduledAt, 
            c.ReviewedAt, 
            c.Reason, 
            c.PublishedPostId,
            c.PublishedAt, 
            c.PublishAttempts,
            c.LastError))
            .ToList();
    }
}
