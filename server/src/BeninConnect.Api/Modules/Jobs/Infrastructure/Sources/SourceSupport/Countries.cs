using System.Net;

namespace BeninConnect.Modules.Jobs.Infrastructure.Sources.SourceSupport;

/// <summary>Codes pays ISO 3 → ISO 2 des pays suivis (Afrique de l'Ouest et voisins).</summary>
internal static class Countries
{
    private static readonly Dictionary<string, string> Iso3 = new(StringComparer.OrdinalIgnoreCase)
    {
        ["BEN"] = "BJ", ["TGO"] = "TG", ["NGA"] = "NG", ["NER"] = "NE", ["BFA"] = "BF", ["GHA"] = "GH", ["CIV"] = "CI", ["SEN"] = "SN",
        ["MLI"] = "ML", ["GIN"] = "GN", ["GNB"] = "GW", ["SLE"] = "SL", ["LBR"] = "LR", ["GMB"] = "GM", ["MRT"] = "MR", ["CPV"] = "CV",
        ["CMR"] = "CM", ["TCD"] = "TD", ["CAF"] = "CF", ["GAB"] = "GA", ["COG"] = "CG", ["COD"] = "CD", ["FRA"] = "FR", ["BEL"] = "BE",
        ["CHE"] = "CH", ["CAN"] = "CA", ["USA"] = "US", ["GBR"] = "GB", ["MAR"] = "MA", ["TUN"] = "TN", ["DZA"] = "DZ", ["KEN"] = "KE"
    };

    public static string FromIso3(string? iso3) => iso3 is not null && Iso3.TryGetValue(iso3, out var iso2) ? iso2 : string.Empty;
}
