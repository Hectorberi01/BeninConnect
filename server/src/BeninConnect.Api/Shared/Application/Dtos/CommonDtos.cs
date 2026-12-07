namespace BeninConnect.Shared.Application.Dtos;

public sealed record PagedResult<T>(IReadOnlyList<T> Items, int TotalCount, int Skip);

public sealed record CountDto(int Count);

public sealed record ReactionDto(Guid UserId, string Emoji);

public sealed record LabelCount(string Label, int Count);
