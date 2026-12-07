using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Messaging.Application;

public sealed record StartMessageEncryptionCommand : ICommand<MessageEncryptionStatusDto>;
