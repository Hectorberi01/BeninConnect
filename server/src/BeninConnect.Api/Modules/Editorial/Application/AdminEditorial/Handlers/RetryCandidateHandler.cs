using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Editorial.Application;

public sealed class RetryCandidateHandler(TimeProvider clock, CandidateChanges candidateChanges) : IRequestHandler<RetryCandidateCommand, CandidateDto>
{
    public Task<CandidateDto> Handle(RetryCandidateCommand request, CancellationToken ct) =>
        candidateChanges.UpdateAsync(request.Id, c => c.Retry(clock.GetUtcNow()), _ => "Nouvelle tentative de publication", ct);
}
