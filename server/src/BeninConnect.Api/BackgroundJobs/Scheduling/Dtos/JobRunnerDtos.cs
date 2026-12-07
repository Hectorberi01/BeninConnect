using System.Collections.Concurrent;
using System.Diagnostics;

namespace BeninConnect.BackgroundJobs.Scheduling.Dtos;

/// <summary>Trigger : « Planifiée » ou « Manuelle : nom de l'administrateur ».</summary>
public sealed record JobRunDto(DateTimeOffset StartedAt, DateTimeOffset FinishedAt, long DurationMs, JobRunStatus Status, string Summary, string Trigger);

public sealed record BackgroundJobDto(
    string Key, string Name, string Module, string Description, string Schedule,
    bool Enabled, bool Scheduled, bool Running, DateTimeOffset? RunningSince, DateTimeOffset? NextRunAt,
    JobRunDto? LastRun, IReadOnlyList<JobRunDto> History);

public sealed record BackgroundJobsOverviewDto(bool SchedulerEnabled, IReadOnlyList<BackgroundJobDto> Jobs);
