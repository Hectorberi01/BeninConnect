using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Modules.Moderation.Domain.Reports;

namespace BeninConnect.Modules.Moderation.Api.Requests;

public sealed record DecisionRequest(ReportDecision Decision, string? Note);
