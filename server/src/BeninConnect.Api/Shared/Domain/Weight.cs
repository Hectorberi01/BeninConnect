using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Shared.Domain;

/// <summary>Poids en kilos, arrondi à 100 g, jamais négatif.</summary>
public readonly record struct Weight : IComparable<Weight>
{
    private Weight(decimal kg) => Kg = kg;

    public decimal Kg { get; }

    public static Weight Zero => new(0);

    public static Weight Kilos(decimal kg) =>
        kg < 0 ? throw new DomainException("Le poids ne peut pas être négatif.") : new Weight(decimal.Round(kg, 1, MidpointRounding.AwayFromZero));

    public int CompareTo(Weight other) => Kg.CompareTo(other.Kg);

    public static Weight operator +(Weight a, Weight b) => new(a.Kg + b.Kg);

    /// <summary>Jamais en dessous de zéro.</summary>
    public static Weight operator -(Weight a, Weight b) => new(Math.Max(0, a.Kg - b.Kg));

    public static bool operator <(Weight a, Weight b) => a.Kg < b.Kg;

    public static bool operator >(Weight a, Weight b) => a.Kg > b.Kg;

    public static bool operator <=(Weight a, Weight b) => a.Kg <= b.Kg;

    public static bool operator >=(Weight a, Weight b) => a.Kg >= b.Kg;

    public override string ToString() => $"{Kg:0.#} kg";
}
