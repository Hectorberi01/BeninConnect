using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Modules.Feed.Contracts;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using BeninConnect.Modules.Editorial.Application.Abstractions;

namespace BeninConnect.Modules.Editorial.Application;

/// <summary>Étape 2 : brouillons rédigés par le LLM, validés ensuite dans la console.</summary>
public sealed class EditorialDrafter(IEditorialDb db, ILlmClient llm, EditorialSettings settings, ILogger<EditorialDrafter> log)
{
    public const string SystemPrompt = """
        Tu rédiges les publications du compte officiel BéninConnect, une application communautaire pour la diaspora béninoise.

        Règles :
        - 2 à 4 phrases, en français, ton chaleureux et factuel.
        - Résume avec tes propres mots. Ne recopie jamais de phrases de la source.
        - N'invente aucun fait, chiffre ou citation absent de l'extrait.
        - Termine par une question courte qui invite la communauté à réagir, si c'est naturel.
        - 1 à 3 hashtags pertinents en fin de texte (ex : #Bénin #Diaspora).
        - Ne mets PAS le lien : il est ajouté automatiquement.
        - Si le sujet n'intéresse pas la diaspora ou est sensible (politique partisane, faits divers violents), réponds uniquement : SKIP
        """;

    /// <summary>Brouillons pour les candidats collectés. Sans LLM configuré : rien (rédaction dans la console).</summary>
    public async Task<(int Drafted, int Skipped)> DraftAsync(CancellationToken ct)
    {
        if (!llm.IsConfigured)
        {
            return (0, 0);
        }

        var batch = await db.Candidates.Where(c => c.Status == CandidateStatus.Collected)
            .OrderBy(c => c.CollectedAt).Take(settings.DraftBatchSize).ToListAsync(ct);
        var (drafted, skipped) = (0, 0);
        foreach (var c in batch)
        {
            try
            {
                var answer = (await llm.CompleteAsync(SystemPrompt, $"Source : {c.SourceName}\nTitre : {c.SourceTitle}\nExtrait : {c.SourceExcerpt}", ct)).Trim();
                if (IsSkip(answer))
                {
                    c.Skip("Écarté automatiquement : hors sujet ou sensible.");
                    skipped++;
                }
                else
                {
                    c.SetDraft(WithSource(answer, c.SourceName, c.SourceUrl));
                    drafted++;
                }
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                log.LogWarning(ex, "Rédaction échouée pour {Id}", c.Id);
                c.RecordDraftFailure(ex.Message);
            }

            await db.SaveChangesAsync(ct);
        }

        return (drafted, skipped);
    }

    /// <summary>« SKIP », « Skip. », « SKIP — hors sujet »… (le modèle n'est pas toujours exact).</summary>
    public static bool IsSkip(string answer) =>
        answer.TrimStart('*', '"', '«', ' ').StartsWith("SKIP", StringComparison.OrdinalIgnoreCase)
        && answer.Length < 80;

    /// <summary>Texte + lien vers la source, raccourci si besoin pour tenir dans une publication.</summary>
    public static string WithSource(string text, string sourceName, string url)
    {
        var footer = $"\n\n📰 {sourceName} : {url}";
        var room = FeedLimits.PostMaxLength - footer.Length;
        var body = text.Trim();
        if (body.Length > room)
        {
            var cut = body[..Math.Max(0, room - 1)];
            var space = cut.LastIndexOf(' ');
            body = (space > room / 2 ? cut[..space] : cut).TrimEnd() + "…";
        }

        return body + footer;
    }
}
