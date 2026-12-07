namespace BeninConnect.Modules.Administration.Application.Dtos;

/// <summary>Kind : Manual, Daily, Weekly, Monthly, Media (photos). Offsite : copie présente dans le stockage distant.</summary>
public sealed record BackupFileDto(string Kind, string Name, long Size, DateTimeOffset CreatedAt, bool CanDelete, bool Offsite = false);

/// <summary>Copie distante (S3) : Kind et Name déduits de la clé « préfixe/dossier/nom ».</summary>
public sealed record RemoteBackupDto(string Kind, string Name, long Size, DateTimeOffset UploadedAt, bool IsLocal);

/// <summary>Copie hors du serveur : bucket S3/R2, dernière synchronisation, contenu distant.</summary>
public sealed record OffsiteStatusDto(
    bool Enabled, string? Bucket, int RetentionDays, int IntervalMinutes, DateTimeOffset? LastSyncAt, string? LastError,
    long RemoteBytes, IReadOnlyList<RemoteBackupDto> Remote);

/// <summary>État des sauvegardes : dossier monté, pg_dump présent, dernière sauvegarde, espace libre, copie distante.</summary>
public sealed record BackupOverviewDto(
    bool DirectoryAvailable, bool CanCreate, string? PgDumpVersion, DateTimeOffset? LastDatabaseBackupAt, long TotalBytes, long? FreeBytes,
    IReadOnlyList<BackupFileDto> Files, OffsiteStatusDto? Offsite = null, BackupScheduleDto? Schedule = null);

/// <summary>Sauvegarde automatique de la base par l'API : heure (UTC), conservation, dernier passage.</summary>
public sealed record BackupScheduleDto(
    bool Enabled, string DailyAtUtc, int KeepDays, int KeepWeeks, int KeepMonths, DateTimeOffset? LastRunAt, string? LastError);

public sealed record MirrorResultDto(int Uploaded, int Deleted, int Remote, DateTimeOffset At);

/// <summary>Objet du stockage distant.</summary>
public sealed record RemoteObject(string Key, long Size, DateTimeOffset LastModified);

public sealed record BackupDownload(Stream Content, string FileName, string ContentType);
