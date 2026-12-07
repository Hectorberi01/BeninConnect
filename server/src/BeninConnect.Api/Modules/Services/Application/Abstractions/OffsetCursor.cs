using System.Text;
using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Application.Abstractions;

/// <summary>Curseur opaque de pagination : position dans la liste triée.</summary>
public static class OffsetCursor
{
    public static string Encode(int offset) => Convert.ToBase64String(Encoding.UTF8.GetBytes($"o:{offset}")).TrimEnd('=');

    public static int Decode(string? cursor)
    {
        if (string.IsNullOrWhiteSpace(cursor))
        {
            return 0;
        }

        try
        {
            var b64 = cursor.PadRight(cursor.Length + (4 - cursor.Length % 4) % 4, '=');
            var text = Encoding.UTF8.GetString(Convert.FromBase64String(b64));
            return text.StartsWith("o:", StringComparison.Ordinal) && int.TryParse(text[2..], out var offset) && offset >= 0
                ? offset
                : throw new FormatException();
        }
        catch (FormatException)
        {
            throw new DomainException("Curseur invalide.");
        }
    }
}
