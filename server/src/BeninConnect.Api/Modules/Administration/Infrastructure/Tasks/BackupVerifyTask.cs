using System.IO.Compression;
using System.Text;
using BeninConnect.Modules.Administration.Application;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.AdminBackups;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.ScheduledTasks;

namespace BeninConnect.Modules.Administration.Infrastructure.Tasks;

/// <summary>
/// Contrôle de la dernière sauvegarde de la base : archive gzip lisible jusqu'au bout, dump terminé par pg_dump,
/// moins de 48 heures, et copie distante de même taille si la copie hors du serveur est configurée.
/// </summary>
public sealed class BackupVerifyTask(BackupSettings settings, IBackupMirror mirror, TimeProvider clock) : IScheduledTask
{
    private static readonly byte[] EndMarker = Encoding.ASCII.GetBytes("dump complete");

    public bool Enabled => true;

    public async Task<string> RunAsync(ScheduledTaskRun run, CancellationToken ct)
    {
        var local = Directory.Exists(settings.Directory) ? LocalBackupFiles.List(settings.Directory) : [];
        var latest = local.Where(f => f.Kind is "Daily" or "Manual" && f.Name.EndsWith(".sql.gz", StringComparison.Ordinal))
            .MaxBy(f => f.CreatedAt) ?? throw new InfrastructureException("Aucune sauvegarde de la base sur le serveur.");

        var age = clock.GetUtcNow() - latest.CreatedAt;
        if (age > TimeSpan.FromHours(48))
        {
            throw new InfrastructureException($"Dernière sauvegarde trop ancienne : {latest.Name} ({(int)age.TotalHours} h).");
        }

        await CheckDumpAsync(LocalBackupFiles.PathOf(settings.Directory, latest.Kind, latest.Name), latest.Name, ct);
        var summary = $"{latest.Name} lisible et complète ({latest.Size / 1024} Ko)";

        if (mirror.Enabled)
        {
            var offsite = await mirror.GetStatusAsync([latest], ct);
            if (!offsite.Remote.Any(r => r.Kind == latest.Kind && r.Name == latest.Name && r.Size == latest.Size))
            {
                throw new InfrastructureException($"{latest.Name} : copie distante absente ou incomplète.{(offsite.LastError is null ? "" : $" {offsite.LastError}")}");
            }

            summary += ", copie distante identique";
        }

        return summary + ".";
    }

    /// <summary>Décompresse tout le fichier (contrôle CRC de gzip) et cherche la marque de fin écrite par pg_dump.</summary>
    internal static async Task CheckDumpAsync(string path, string name, CancellationToken ct)
    {
        var tail = new byte[4096];
        var tailLength = 0;
        try
        {
            await using var file = File.OpenRead(path);
            await using var gzip = new GZipStream(file, CompressionMode.Decompress);
            var buffer = new byte[81920];
            int read;
            while ((read = await gzip.ReadAsync(buffer, ct)) > 0)
            {
                // Garde les 4 derniers Ko lus
                if (read >= tail.Length)
                {
                    Array.Copy(buffer, read - tail.Length, tail, 0, tail.Length);
                    tailLength = tail.Length;
                }
                else
                {
                    var keep = Math.Min(tailLength, tail.Length - read);
                    Array.Copy(tail, tailLength - keep, tail, 0, keep);
                    Array.Copy(buffer, 0, tail, keep, read);
                    tailLength = keep + read;
                }
            }
        }
        catch (InvalidDataException)
        {
            throw new InfrastructureException($"{name} : archive gzip corrompue.");
        }

        if (tail.AsSpan(0, tailLength).IndexOf(EndMarker) < 0)
        {
            throw new InfrastructureException($"{name} : sauvegarde incomplète (fin du dump absente).");
        }
    }
}
