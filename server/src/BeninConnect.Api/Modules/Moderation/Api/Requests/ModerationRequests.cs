using BeninConnect.Modules.Moderation.Domain;

namespace BeninConnect.Modules.Moderation.Api;

public sealed record DecisionRequest(ReportDecision Decision, string? Note);
