using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Editorial.Application;

public sealed class RejectCandidateHandler(IAdminSession admin, TimeProvider clock, CandidateChanges candidateChanges) : IRequestHandler<RejectCandidateCommand, CandidateDto>
{
    public async Task<CandidateDto> Handle(RejectCandidateCommand request, CancellationToken ct)
    {
        var me = await admin.GetAsync(ct);
        return await candidateChanges.UpdateAsync(request.Id, c => c.Reject(me.Id, request.Reason, clock.GetUtcNow()), c => c.Reason ?? "Sans motif", ct);
    }
}
