using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Application;

public sealed class GetMessageEncryptionStatusHandler(IMessageEncryptionJob job, MessageEncryptionSupport support) : IRequestHandler<GetMessageEncryptionStatusQuery, MessageEncryptionStatusDto>
{
    public async Task<MessageEncryptionStatusDto> Handle(GetMessageEncryptionStatusQuery request, CancellationToken ct)
    {
        await support.EnsureRoleAsync(ct);
        return await job.StatusAsync(ct);
    }
}
