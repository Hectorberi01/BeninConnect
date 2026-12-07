using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.Commands;

public sealed record CreateBackupCommand : ICommand<BackupFileDto>;

public sealed record DeleteBackupCommand(string Name) : ICommand<bool>;

public sealed record SyncOffsiteCommand : ICommand<MirrorResultDto>;
