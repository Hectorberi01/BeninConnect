using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Shared.Domain;

/// <summary>Montant dans une devise (code ISO à 3 lettres), arrondi au centime. Aucune opération entre deux devises.</summary>
public readonly record struct Money : IComparable<Money>
{
    private Money(decimal amount, string currency)
    {
        Amount = amount;
        Currency = currency;
    }

    public decimal Amount { get; }

    public string Currency { get; }

    public static Money Of(decimal amount, string currency)
    {
        if (amount < 0)
        {
            throw new DomainException("Le montant ne peut pas être négatif.");
        }

        return new Money(decimal.Round(amount, 2, MidpointRounding.AwayFromZero), NormalizeCurrency(currency));
    }

    public static Money Zero(string currency) => Of(0, currency);

    /// <summary>« eur » → « EUR » ; refuse tout ce qui n'est pas un code à 3 lettres.</summary>
    public static string NormalizeCurrency(string? currency)
    {
        var code = (currency ?? string.Empty).Trim().ToUpperInvariant();
        return code.Length == 3 && code.All(char.IsAsciiLetterUpper) ? code : throw new DomainException("Devise invalide (code à 3 lettres).");
    }

    public Money Add(Money other) => new(Amount + Same(other).Amount, Currency);

    public Money Subtract(Money other) => Of(Amount - Same(other).Amount, Currency);

    public Money Multiply(decimal factor) => Of(Amount * factor, Currency);

    public int CompareTo(Money other) => Amount.CompareTo(Same(other).Amount);

    public static Money operator +(Money a, Money b) => a.Add(b);

    public static Money operator -(Money a, Money b) => a.Subtract(b);

    public static Money operator *(Money a, decimal factor) => a.Multiply(factor);

    public static bool operator <(Money a, Money b) => a.CompareTo(b) < 0;

    public static bool operator >(Money a, Money b) => a.CompareTo(b) > 0;

    public static bool operator <=(Money a, Money b) => a.CompareTo(b) <= 0;

    public static bool operator >=(Money a, Money b) => a.CompareTo(b) >= 0;

    public override string ToString() => $"{Amount:0.##} {Currency}";

    private Money Same(Money other) =>
        other.Currency == Currency ? other : throw new DomainException($"Devises différentes : {Currency} et {other.Currency}.");
}
