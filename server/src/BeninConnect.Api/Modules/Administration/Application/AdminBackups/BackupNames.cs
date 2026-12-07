using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Administration.Application.AdminBackups;

/// <summary>Noms acceptés : pas de chemin, extensions de sauvegarde uniquement.</summary>
public static class BackupNames
{
    public static readonly IReadOnlyDictionary<string, string> Folders = new Dictionary<string, string>
    {
        ["Manual"] = "manual", ["Daily"] = "daily", ["Weekly"] = "weekly", ["Monthly"] = "monthly", ["Media"] = "media"
    };

    public static bool IsValid(string name) =>
        name.Length is > 0 and <= 120 && !name.Contains("..") && !name.StartsWith('.')
        && name.All(c => char.IsAsciiLetterOrDigit(c) || c is '-' or '_' or '.')
        && (name.EndsWith(".sql.gz", StringComparison.Ordinal) || name.EndsWith(".tar.gz", StringComparison.Ordinal));

    public static void EnsureValid(string kind, string name)
    {
        if (!Folders.ContainsKey(kind) || !IsValid(name))
        {
            throw new DomainException("Nom de sauvegarde invalide.");
        }
    }
}
