using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Application;

public sealed record GetMessageEncryptionStatusQuery : IQuery<MessageEncryptionStatusDto>;
