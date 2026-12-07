using BeninConnect.Modules.Jobs.Domain;

namespace BeninConnect.Modules.Jobs.Application;

/// <summary>Identifiants de la source pour un import (jamais de donnée personnelle de membre).</summary>
public sealed record JobSourceContext(string? ClientId, string? Secret);

public sealed record ImportReport(JobSource Source, int Fetched, int Added, int Updated, int Duplicates, int Hidden, int Expired, IReadOnlyList<string> Errors);
