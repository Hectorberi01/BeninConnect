using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Shared.Domain;

namespace BeninConnect.Modules.Editorial.Application;

public sealed class RunEditorialStepHandler(EditorialSteps steps, IAdminSession admin) : IRequestHandler<RunEditorialStepCommand, PipelineReport>
{
    public async Task<PipelineReport> Handle(RunEditorialStepCommand request, CancellationToken ct)
    {
        var report = request.Step switch
        {
            "collect" => await steps.CollectAsync(ct),
            "draft" => await steps.DraftAsync(ct),
            "publish" => await steps.PublishAsync(ct),
            _ => throw new DomainException("Étape inconnue (collect, draft ou publish).")
        };
        await admin.LogAsync($"Éditorial : étape « {request.Step} » lancée", "Editorial", null, report.ToString(), ct);
        return report;
    }
}
