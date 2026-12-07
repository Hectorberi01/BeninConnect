using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Commands;

public sealed record StartMessageEncryptionCommand : ICommand<MessageEncryptionStatusDto>;
