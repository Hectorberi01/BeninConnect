namespace BeninConnect.Shared.Application.Common;

public static class Text
{
    public static string Excerpt(string? text, int max = 80)
    {
        var value = (text ?? string.Empty).ReplaceLineEndings(" ").Trim();
        return value.Length <= max ? value : value[..(max - 1)].TrimEnd() + "…";
    }

    public static (int Skip, int Take) Page(int skip, int take) => (Math.Max(0, skip), Math.Clamp(take, 1, 100));

    public static string? Like(string? search) => string.IsNullOrWhiteSpace(search) ? null : search.Trim().ToLowerInvariant();
}
