using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.Commands;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial.Handlers;

public sealed class RetryCandidateHandler(TimeProvider clock, CandidateChanges candidateChanges) : IRequestHandler<RetryCandidateCommand, CandidateDto>
{
    public Task<CandidateDto> Handle(RetryCandidateCommand request, CancellationToken ct) =>
        candidateChanges.UpdateAsync(request.Id, c => c.Retry(clock.GetUtcNow()), _ => "Nouvelle tentative de publication", ct);
}
