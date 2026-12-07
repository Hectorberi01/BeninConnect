namespace BeninConnect.Shared.Api.Requests;

public sealed record IdsRequest(IReadOnlyList<Guid> Ids);

public sealed record ContentRequest(string Content);

public sealed record ReactionRequest(string Emoji);

public sealed record ReasonRequest(string? Reason);
