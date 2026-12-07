using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Editorial.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.Abstractions;
using BeninConnect.Modules.Editorial.Application.Commands;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial.Handlers;

public sealed class CreateManualDraftHandler(IEditorialDb db, IAdminSession admin, TimeProvider clock, CandidateViews candidateViews) : IRequestHandler<CreateManualDraftCommand, CandidateDto>
{
    public async Task<CandidateDto> Handle(CreateManualDraftCommand request, CancellationToken ct)
    {
        var candidate = ContentCandidate.CreateManual(request.Content, request.Images ?? [], clock.GetUtcNow());
        db.Candidates.Add(candidate);
        await db.SaveChangesAsync(ct);
        await admin.LogAsync("Brouillon éditorial créé", "Editorial", candidate.Id, candidate.SourceTitle, ct);
        return (await candidateViews.DescribeAsync([candidate], ct))[0];
    }
}
