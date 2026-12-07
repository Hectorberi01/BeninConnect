using BeninConnect.Shared.Application.Dtos;

namespace BeninConnect.Shared.Application.Common;

public static class ReactionMapping
{
    public static List<ReactionDto> ToDto(this IEnumerable<Domain.Reaction> reactions) =>
        reactions.OrderBy(r => r.ReactedAt).Select(r => new ReactionDto(r.UserId, r.Emoji)).ToList();
}
