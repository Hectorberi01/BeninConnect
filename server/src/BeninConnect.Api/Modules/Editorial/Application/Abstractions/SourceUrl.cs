using System.Net;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;

namespace BeninConnect.Modules.Editorial.Application.Abstractions;

/// <summary>Adresse d'article comparable : sans fragment ni paramètres de suivi (utm_*, fbclid…), paramètres triés.</summary>
public static partial class SourceUrl
{
    private static readonly string[] Tracking = ["fbclid", "gclid", "mc_cid", "mc_eid", "igshid", "ref", "ref_src"];

    public static string? Absolute(string? link, string feedUrl)
    {
        if (string.IsNullOrWhiteSpace(link))
        {
            return null;
        }

        // « /actu/1 » : relatif au flux (sous Linux, .NET le lirait sinon comme file:///actu/1)
        var value = link.Trim();
        Uri? uri = null;
        var absolute = value.Contains("://", StringComparison.Ordinal) && Uri.TryCreate(value, UriKind.Absolute, out uri);
        if (!absolute && !(Uri.TryCreate(feedUrl, UriKind.Absolute, out var root) && Uri.TryCreate(root, value, out uri)))
        {
            return null;
        }

        if (uri is null)
        {
            return null;
        }

        return uri.Scheme is "http" or "https" ? uri.ToString() : null;
    }

    public static string Normalize(string url)
    {
        var uri = new Uri(url);
        var query = uri.Query.TrimStart('?').Split('&', StringSplitOptions.RemoveEmptyEntries)
            .Where(p =>
            {
                var key = p.Split('=')[0].ToLowerInvariant();
                return !key.StartsWith("utm_", StringComparison.Ordinal) && !Tracking.Contains(key);
            })
            .Order(StringComparer.Ordinal)
            .ToList();
        var path = uri.AbsolutePath.TrimEnd('/');
        var host = uri.Host.ToLowerInvariant();
        if (host.StartsWith("www.", StringComparison.Ordinal))
        {
            host = host[4..];
        }

        return query.Count > 0 ? $"{host}{path}?{string.Join('&', query)}" : $"{host}{path}";
    }

    public static string Hash(string url) => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(Normalize(url))));

    /// <summary>Texte brut : balises retirées, entités décodées (&amp;amp;, &amp;#39;…), espaces réduits.</summary>
    public static string PlainText(string html) =>
        Spaces().Replace(WebUtility.HtmlDecode(Tags().Replace(html, " ")), " ").Trim();

    [GeneratedRegex("<[^>]*>")]
    private static partial Regex Tags();

    [GeneratedRegex(@"\s+")]
    private static partial Regex Spaces();
}
