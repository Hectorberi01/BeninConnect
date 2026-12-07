using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Editorial.Application;

public sealed class EditDraftHandler(CandidateChanges candidateChanges) : IRequestHandler<EditDraftCommand, CandidateDto>
{
    public Task<CandidateDto> Handle(EditDraftCommand request, CancellationToken ct) =>
        candidateChanges.UpdateAsync(request.Id, c => c.EditDraft(request.Content, request.Images), null, ct);
}
