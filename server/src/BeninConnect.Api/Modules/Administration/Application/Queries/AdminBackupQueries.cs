using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.Queries;

public sealed record GetBackupsQuery : IQuery<BackupOverviewDto>;

public sealed record DownloadBackupQuery(string Kind, string Name) : IQuery<BackupDownload>;

public sealed record DownloadOffsiteQuery(string Kind, string Name) : IQuery<BackupDownload>;
