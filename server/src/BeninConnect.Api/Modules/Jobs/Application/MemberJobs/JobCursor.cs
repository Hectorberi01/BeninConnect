using System.Text;
using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Jobs.Application.MemberJobs;

/// <summary>Curseur opaque : date de publication + numéro d'ordre de la dernière offre reçue.</summary>
public static class JobCursor
{
    public static string Encode(DateTimeOffset publishedAt, long number) =>
        Convert.ToBase64String(Encoding.UTF8.GetBytes($"{publishedAt.UtcTicks}:{number}")).TrimEnd('=').Replace('+', '-').Replace('/', '_');

    public static (DateTimeOffset PublishedAt, long Number)? Decode(string? cursor)
    {
        if (string.IsNullOrWhiteSpace(cursor))
        {
            return null;
        }

        try
        {
            var b64 = cursor.Replace('-', '+').Replace('_', '/');
            b64 = b64.PadRight(b64.Length + (4 - b64.Length % 4) % 4, '=');
            var parts = Encoding.UTF8.GetString(Convert.FromBase64String(b64)).Split(':');
            return (new DateTimeOffset(long.Parse(parts[0]), TimeSpan.Zero), long.Parse(parts[1]));
        }
        catch (Exception ex) when (ex is FormatException or IndexOutOfRangeException or OverflowException or ArgumentOutOfRangeException)
        {
            throw new DomainException("Curseur invalide.");
        }
    }
}
