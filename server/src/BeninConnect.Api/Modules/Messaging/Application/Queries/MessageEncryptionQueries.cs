using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Messaging.Application.Queries;

public sealed record GetMessageEncryptionStatusQuery : IQuery<MessageEncryptionStatusDto>;
