using BeninConnect.Shared.Application;
using BeninConnect.Modules.Editorial.Application.Commands;
using BeninConnect.Modules.Editorial.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial.Handlers;

public sealed class EditDraftHandler(CandidateChanges candidateChanges) : IRequestHandler<EditDraftCommand, CandidateDto>
{
    public Task<CandidateDto> Handle(EditDraftCommand request, CancellationToken ct) =>
        candidateChanges.UpdateAsync(request.Id, c => c.EditDraft(request.Content, request.Images), null, ct);
}
