using BeninConnect.Modules.Media.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Media.Application;

public sealed class DeleteReleasedAttachments(AttachmentStore store) : IIntegrationEventHandler<AttachmentsReleased>
{
    public async Task Handle(AttachmentsReleased e, CancellationToken ct)
    {
        foreach (var name in e.Names.Distinct())
        {
            await store.DeleteAsync(name, ct);
        }
    }
}
