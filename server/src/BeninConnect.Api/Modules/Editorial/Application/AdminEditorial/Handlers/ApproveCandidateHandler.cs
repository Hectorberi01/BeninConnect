using BeninConnect.Modules.Administration.Contracts;
using BeninConnect.Modules.Communities.Contracts;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.Commands;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial.Handlers;

public sealed class ApproveCandidateHandler(ICommunityDirectory communityDirectory, IAdminSession admin, TimeProvider clock, CandidateChanges candidateChanges) : IRequestHandler<ApproveCandidateCommand, CandidateDto>
{
    public async Task<CandidateDto> Handle(ApproveCandidateCommand request, CancellationToken ct)
    {
        if (request.CommunityId is { } id && !(await communityDirectory.GetInfosAsync([id], ct)).ContainsKey(id))
        {
            throw new NotFoundException("Communauté");
        }

        var me = await admin.GetAsync(ct);
        var now = clock.GetUtcNow();
        return await candidateChanges.UpdateAsync(request.Id,
            c => c.Approve(me.Id, request.Content, request.ScheduledAt ?? now, request.CommunityId, request.Images ?? [], now),
            c => $"Publication programmée le {c.ScheduledAt:dd/MM/yyyy HH:mm} UTC", ct);
    }
}
