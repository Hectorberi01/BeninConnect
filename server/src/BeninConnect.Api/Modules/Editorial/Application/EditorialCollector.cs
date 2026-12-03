using BeninConnect.Modules.Editorial.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace BeninConnect.Modules.Editorial.Application;

public sealed record PipelineReport(int Collected, int Drafted, int Skipped, int Published, int Failed);

/// <summary>Étape 1 de la chaîne éditoriale : collecte RSS des sources actives en candidats. Ne publie rien.</summary>
public sealed class EditorialCollector(IEditorialDb db, IFeedReader feeds, EditorialSettings settings, TimeProvider clock, ILogger<EditorialCollector> log)
{
    /// <summary>Lit les sources actives et crée les candidats nouveaux. Ne publie rien.</summary>
    public async Task<int> CollectAsync(CancellationToken ct)
    {
        var total = 0;
        foreach (var source in await db.Sources.Where(s => s.IsEnabled).OrderBy(s => s.Name).ToListAsync(ct))
        {
            var now = clock.GetUtcNow();
            try
            {
                var items = await feeds.ReadAsync(source.Url, settings.MaxItemsPerSource, ct);
                var fresh = items
                    .Select(i => (Item: i, Hash: SourceUrl.Hash(i.Url)))
                    .DistinctBy(x => x.Hash) // même article deux fois dans le flux
                    .ToList();
                var hashes = fresh.Select(x => x.Hash).ToList();
                var known = (await db.Candidates.Where(c => hashes.Contains(c.SourceHash)).Select(c => c.SourceHash).ToListAsync(ct)).ToHashSet();

                var added = 0;
                foreach (var (item, hash) in fresh.Where(x => !known.Contains(x.Hash)))
                {
                    db.Candidates.Add(ContentCandidate.Collect(source.Id, source.Name, item.Url, hash, item.Title, item.Summary, now));
                    added++;
                }

                source.MarkFetched(added, now);
                await db.SaveChangesAsync(ct);
                total += added;
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                // Une source en panne ne bloque pas les autres
                log.LogWarning(ex, "Collecte éditoriale échouée pour {Source}", source.Name);
                db.DiscardChanges(); // candidats non enregistrés oubliés
                source.MarkFailed(ex.Message, now);
                await db.SaveChangesAsync(ct);
            }
        }

        return total;
    }
}
