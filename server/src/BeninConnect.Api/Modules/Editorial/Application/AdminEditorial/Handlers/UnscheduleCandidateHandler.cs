using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Editorial.Application;

public sealed class UnscheduleCandidateHandler(CandidateChanges candidateChanges) : IRequestHandler<UnscheduleCandidateCommand, CandidateDto>
{
    public Task<CandidateDto> Handle(UnscheduleCandidateCommand request, CancellationToken ct) =>
        candidateChanges.UpdateAsync(request.Id, c => c.Unschedule(), _ => "Programmation annulée", ct);
}
