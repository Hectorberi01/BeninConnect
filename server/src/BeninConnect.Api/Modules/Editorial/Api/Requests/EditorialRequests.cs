using Microsoft.AspNetCore.Mvc;

namespace BeninConnect.Modules.Editorial.Api.Requests;

public sealed record DraftRequest(string Content, IReadOnlyList<string>? Images = null);

public sealed record ApproveRequest(string Content, DateTimeOffset? ScheduledAt, Guid? CommunityId, IReadOnlyList<string>? Images);

public sealed record RejectRequest(string? Reason);

public sealed record SourceRequest(string Name, string Url, bool IsEnabled = true);
