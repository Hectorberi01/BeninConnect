using System.Text;
using System.Text.RegularExpressions;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Shared.Domain;

/// <summary>Numéro de téléphone : « + » et chiffres, séparateurs ramenés à une espace, 8 à 15 chiffres.</summary>
public readonly partial record struct PhoneNumber
{
    private PhoneNumber(string value) => Value = value;

    public string Value { get; }

    /// <summary>
    /// Numéro saisi ou collé : chiffres et « + » gardés, séparateurs ramenés à une espace,
    /// caractères invisibles (marques de direction ajoutées par iOS, espaces insécables) retirés. null : vide.
    /// </summary>
    public static string? Normalize(string? value)
    {
        var sb = new StringBuilder();
        foreach (var ch in value ?? string.Empty)
        {
            if (char.IsAsciiDigit(ch) || ch == '+')
            {
                sb.Append(ch);
            }
            else if (char.IsWhiteSpace(ch) || ch is '.' or '-' or '/' or '(' or ')')
            {
                sb.Append(' ');
            }
        }

        var text = Spaces().Replace(sb.ToString(), " ").Trim();
        if (text.Length > 20)
        {
            text = text.Replace(" ", "");
        }

        return text.Length == 0 ? null : text;
    }

    /// <summary>null : aucun numéro saisi.</summary>
    public static PhoneNumber? ParseOptional(string? value)
    {
        if (Normalize(value) is not { } phone)
        {
            return null;
        }

        if (!Pattern().IsMatch(phone) || phone.Count(char.IsAsciiDigit) is < 8 or > 15)
        {
            throw new DomainException("Numéro de téléphone invalide (format international conseillé : +33…, +229…).");
        }

        return new PhoneNumber(phone);
    }

    public override string ToString() => Value;

    [GeneratedRegex(@"^\+?[0-9][0-9 ]*$")]
    private static partial Regex Pattern();

    [GeneratedRegex(@"\s+")]
    private static partial Regex Spaces();
}
