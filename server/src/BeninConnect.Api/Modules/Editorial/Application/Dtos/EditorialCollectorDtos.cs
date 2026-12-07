namespace BeninConnect.Modules.Editorial.Application.Dtos;

public sealed record PipelineReport(int Collected, int Drafted, int Skipped, int Published, int Failed);
