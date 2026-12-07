using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Editorial.Application.Abstractions;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial;

/// <summary>Étapes de la chaîne lancées depuis la console : collecte, rédaction, publication.</summary>
public sealed class EditorialSteps(EditorialCollector collector, EditorialDrafter drafter, EditorialPublisher publisher, ILlmClient llm)
{
    public async Task<PipelineReport> CollectAsync(CancellationToken ct) => new(await collector.CollectAsync(ct), 0, 0, 0, 0);

    public async Task<PipelineReport> DraftAsync(CancellationToken ct)
    {
        if (!llm.IsConfigured)
        {
            throw new DomainException("Rédaction automatique non configurée (Editorial__Llm__ApiKey) : rédigez les brouillons dans la console.");
        }

        var (drafted, skipped) = await drafter.DraftAsync(ct);
        return new PipelineReport(0, drafted, skipped, 0, 0);
    }

    public async Task<PipelineReport> PublishAsync(CancellationToken ct)
    {
        var (published, failed) = await publisher.PublishDueAsync(ct);
        return new PipelineReport(0, 0, 0, published, failed);
    }
}
