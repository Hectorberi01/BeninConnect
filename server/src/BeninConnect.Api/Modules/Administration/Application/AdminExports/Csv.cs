using System.Globalization;
using System.Text;

namespace BeninConnect.Modules.Administration.Application.AdminExports;

/// <summary>Format CSV : point-virgule + BOM UTF-8, ouverture directe dans Excel en français.</summary>
public static class Csv
{
    public static string Write(List<string[]> rows)
    {
        var sb = new StringBuilder("﻿");
        foreach (var row in rows)
        {
            sb.AppendJoin(';', row.Select(Escape)).Append("\r\n");
        }

        return sb.ToString();
    }

    public static string Escape(string value)
    {
        // Neutralise les formules (=, +, -, @) interprétées par les tableurs.
        var safe = value.Length > 0 && "=+-@".Contains(value[0]) ? "'" + value : value;
        return safe.IndexOfAny([';', '"', '\n', '\r']) >= 0 ? $"\"{safe.Replace("\"", "\"\"")}\"" : safe;
    }

    public static string Date(DateTimeOffset d) => d.ToString("yyyy-MM-dd HH:mm", CultureInfo.InvariantCulture);
}
