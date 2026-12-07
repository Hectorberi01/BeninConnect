using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Modules.Identity.Contracts;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using BeninConnect.Modules.Editorial.Application.Abstractions;

namespace BeninConnect.Modules.Editorial.Application;

/// <summary>Étape 3 : publication programmée des candidats validés, au nom du compte officiel.</summary>
public sealed class EditorialPublisher(
    IEditorialDb db, IFeedPublishing feedPublishing, IOfficialAccount officialAccount, EditorialSettings settings, TimeProvider clock, ILogger<EditorialPublisher> log)
{
    /// <summary>Publie, au nom du compte officiel, les candidats validés dont l'heure est passée.</summary>
    public async Task<(int Published, int Failed)> PublishDueAsync(CancellationToken ct)
    {
        var now = clock.GetUtcNow();
        var due = await db.Candidates.Where(c => c.Status == CandidateStatus.Approved && c.ScheduledAt <= now)
            .OrderBy(c => c.ScheduledAt).Take(settings.PublishBatchSize).ToListAsync(ct);
        if (due.Count == 0)
        {
            return (0, 0);
        }

        var author = await OfficialAccountAsync(ct);
        var (published, failed) = (0, 0);
        foreach (var c in due)
        {
            try
            {
                var postId = await feedPublishing.PublishAsAsync(author, c.DraftContent!, c.TargetCommunityId, c.Images, ct);
                c.MarkPublished(postId, clock.GetUtcNow());
                published++;
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                log.LogError(ex, "Publication éditoriale échouée pour {Id}", c.Id);
                c.MarkPublishFailed(ex.Message);
                failed++;
            }

            // Après chaque publication : pas de double envoi si la suivante échoue
            await db.SaveChangesAsync(ct);
        }

        return (published, failed);
    }

    public Task<Guid> OfficialAccountAsync(CancellationToken ct) =>
        officialAccount.EnsureOfficialAccountAsync(settings.OfficialName, settings.OfficialEmail, settings.OfficialBio, ct);
}
