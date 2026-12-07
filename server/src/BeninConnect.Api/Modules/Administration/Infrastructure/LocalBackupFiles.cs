using BeninConnect.Modules.Administration.Application;
using Microsoft.Extensions.Configuration;
using Npgsql;
using BeninConnect.Modules.Administration.Application.AdminBackups;
using BeninConnect.Modules.Administration.Application.Dtos;

namespace BeninConnect.Modules.Administration.Infrastructure;

/// <summary>Sauvegardes présentes sur le disque (dossiers manual, daily, weekly, monthly, media).</summary>
public static class LocalBackupFiles
{
    public static List<BackupFileDto> List(string root)
    {
        var result = new List<BackupFileDto>();
        foreach (var (kind, folder) in BackupNames.Folders)
        {
            var dir = Path.Combine(root, folder);
            if (!Directory.Exists(dir))
            {
                continue;
            }

            foreach (var file in new DirectoryInfo(dir).EnumerateFiles())
            {
                // Liens « -latest » du conteneur de sauvegarde : doublons
                if (!BackupNames.IsValid(file.Name) || file.Name.Contains("-latest", StringComparison.Ordinal) || file.LinkTarget is not null)
                {
                    continue;
                }

                result.Add(new BackupFileDto(kind, file.Name, file.Length, file.LastWriteTimeUtc, kind == "Manual"));
            }
        }

        return result.OrderByDescending(f => f.CreatedAt).ToList();
    }

    public static string PathOf(string root, string kind, string name) => Path.Combine(root, BackupNames.Folders[kind], name);
}
