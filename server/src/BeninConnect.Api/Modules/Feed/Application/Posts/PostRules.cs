using BeninConnect.Modules.Feed.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Feed.Domain.Posts;

namespace BeninConnect.Modules.Feed.Application.Posts;

public static class PostRules
{
    public static IEnumerable<(string, string)> Images(IReadOnlyList<string>? images)
    {
        if (images is null)
        {
            yield break;
        }

        if (images.Count > Post.MaxImages)
        {
            yield return (nameof(Images), $"Une publication contient au plus {Post.MaxImages} photos.");
        }

        foreach (var error in images.SelectMany(i => Rules.ImagePath(nameof(Images), i)))
        {
            yield return error;
        }
    }
}
