using System.Text.RegularExpressions;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Shared.Domain;

/// <summary>Adresse email : forme valide, stockée en minuscules sans espaces autour.</summary>
public readonly partial record struct EmailAddress
{
    private EmailAddress(string value) => Value = value;

    public string Value { get; }

    public static string Normalize(string email) => email.Trim().ToLowerInvariant();

    public static bool IsValid(string? email) => !string.IsNullOrWhiteSpace(email) && Pattern().IsMatch(email.Trim());

    public static EmailAddress Parse(string email) =>
        IsValid(email) ? new EmailAddress(Normalize(email)) : throw new DomainException("L'adresse email n'est pas valide.");

    public override string ToString() => Value;

    [GeneratedRegex(@"^[^@\s]+@[^@\s]+\.[^@\s]+$")]
    private static partial Regex Pattern();
}
