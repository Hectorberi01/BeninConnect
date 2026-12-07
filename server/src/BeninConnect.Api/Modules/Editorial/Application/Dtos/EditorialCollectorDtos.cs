namespace BeninConnect.Modules.Editorial.Application;

public sealed record PipelineReport(int Collected, int Drafted, int Skipped, int Published, int Failed);
