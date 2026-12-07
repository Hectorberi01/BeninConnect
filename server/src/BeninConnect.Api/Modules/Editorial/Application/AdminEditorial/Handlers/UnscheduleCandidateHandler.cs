using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.Commands;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial.Handlers;

public sealed class UnscheduleCandidateHandler(CandidateChanges candidateChanges) : IRequestHandler<UnscheduleCandidateCommand, CandidateDto>
{
    public Task<CandidateDto> Handle(UnscheduleCandidateCommand request, CancellationToken ct) =>
        candidateChanges.UpdateAsync(request.Id, c => c.Unschedule(), _ => "Programmation annulée", ct);
}
