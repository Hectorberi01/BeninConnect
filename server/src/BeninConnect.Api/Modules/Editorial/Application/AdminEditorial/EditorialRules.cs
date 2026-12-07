using BeninConnect.Modules.Feed.Contracts;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Editorial.Application.AdminEditorial;

public static class EditorialRules
{
    public const int MaxImages = 10;

    public static IEnumerable<(string, string)> Post(string content, IReadOnlyList<string>? images) =>
        Rules.Length("Content", content, "La publication", 3, FeedLimits.PostMaxLength)
            .Concat((images ?? []).SelectMany(i => Rules.ImagePath("Images", i)))
            .Concat((images?.Count ?? 0) > MaxImages ? [("Images", $"{MaxImages} photos au plus.")] : []);
}
