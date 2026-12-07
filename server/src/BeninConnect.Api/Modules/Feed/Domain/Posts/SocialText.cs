using System.Text.RegularExpressions;

namespace BeninConnect.Modules.Feed.Domain.Posts;

/// <summary>Hashtags (#Cotonou) et mentions (identifiants de membres) d'un texte.</summary>
public static partial class SocialText
{
    public const int MaxTags = 20;
    public const int MaxMentions = 20;

    /// <summary>Hashtags en minuscules, sans le #, sans doublon.</summary>
    public static List<string> Tags(string text) =>
        TagRegex().Matches(text).Select(m => m.Groups[1].Value.ToLowerInvariant()).Distinct().Take(MaxTags).ToList();

    public static string NormalizeTag(string tag) => tag.Trim().TrimStart('#').ToLowerInvariant();

    public static List<Guid> Mentions(IEnumerable<Guid>? ids, Guid authorId) =>
        (ids ?? []).Where(id => id != Guid.Empty && id != authorId).Distinct().Take(MaxMentions).ToList();

    [GeneratedRegex(@"(?<![\p{L}\p{N}_])#([\p{L}\p{N}_]{2,40})")]
    private static partial Regex TagRegex();
}
