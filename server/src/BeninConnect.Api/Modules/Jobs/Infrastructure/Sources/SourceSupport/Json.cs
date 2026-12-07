using System.Net;
using System.Text.Json;

namespace BeninConnect.Modules.Jobs.Infrastructure.Sources.SourceSupport;

/// <summary>Lecture tolérante du JSON des sources (champ absent ou de mauvais type : null).</summary>
internal static class Json
{
    public static JsonElement? Get(this JsonElement e, params string[] path)
    {
        var current = e;
        foreach (var name in path)
        {
            if (current.ValueKind != JsonValueKind.Object || !current.TryGetProperty(name, out current))
            {
                return null;
            }
        }

        return current.ValueKind is JsonValueKind.Null or JsonValueKind.Undefined ? null : current;
    }

    public static string? Str(this JsonElement e, params string[] path) => e.Get(path) switch
    {
        { ValueKind: JsonValueKind.String } v => v.GetString(),
        { ValueKind: JsonValueKind.Number } v => v.GetRawText(),
        _ => null
    };

    public static double? Num(this JsonElement e, params string[] path) => e.Get(path) switch
    {
        { ValueKind: JsonValueKind.Number } v => v.GetDouble(),
        { ValueKind: JsonValueKind.String } v when double.TryParse(v.GetString(), System.Globalization.NumberStyles.Float,
            System.Globalization.CultureInfo.InvariantCulture, out var d) => d,
        _ => null
    };

    public static bool? Bool(this JsonElement e, params string[] path) => e.Get(path) switch
    {
        { ValueKind: JsonValueKind.True } => true,
        { ValueKind: JsonValueKind.False } => false,
        _ => null
    };

    public static DateTimeOffset? Date(this JsonElement e, params string[] path) =>
        DateTimeOffset.TryParse(e.Str(path), System.Globalization.CultureInfo.InvariantCulture,
            System.Globalization.DateTimeStyles.AssumeUniversal, out var d) ? d.ToUniversalTime() : null;

    public static IEnumerable<JsonElement> Items(this JsonElement e, params string[] path) =>
        e.Get(path) is { ValueKind: JsonValueKind.Array } a ? a.EnumerateArray() : [];

    /// <summary>Premier élément d'un tableau (ReliefWeb : source, ville, pays sont des tableaux).</summary>
    public static JsonElement? First(this JsonElement e, params string[] path) =>
        e.Get(path) switch
        {
            { ValueKind: JsonValueKind.Array } a => a.EnumerateArray().Cast<JsonElement?>().FirstOrDefault(),
            { ValueKind: JsonValueKind.Object } o => o,
            _ => null
        };
}
