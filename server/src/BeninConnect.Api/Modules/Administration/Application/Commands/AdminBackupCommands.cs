using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

public sealed record CreateBackupCommand : ICommand<BackupFileDto>;

public sealed record DeleteBackupCommand(string Name) : ICommand<bool>;

public sealed record SyncOffsiteCommand : ICommand<MirrorResultDto>;
