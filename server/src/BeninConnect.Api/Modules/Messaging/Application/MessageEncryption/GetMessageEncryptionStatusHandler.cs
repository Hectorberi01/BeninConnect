using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Modules.Messaging.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.MessageEncryption;

public sealed class GetMessageEncryptionStatusHandler(IMessageEncryptionJob job, MessageEncryptionSupport support) : IRequestHandler<GetMessageEncryptionStatusQuery, MessageEncryptionStatusDto>
{
    public async Task<MessageEncryptionStatusDto> Handle(GetMessageEncryptionStatusQuery request, CancellationToken ct)
    {
        await support.EnsureRoleAsync(ct);
        return await job.StatusAsync(ct);
    }
}
