using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

public sealed record GetBackupsQuery : IQuery<BackupOverviewDto>;

public sealed record DownloadBackupQuery(string Kind, string Name) : IQuery<BackupDownload>;

public sealed record DownloadOffsiteQuery(string Kind, string Name) : IQuery<BackupDownload>;
