using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Api.Tests;

/// <summary>Value objects partagés : montant, poids, email, téléphone.</summary>
public sealed class ValueObjectTests
{
    [Fact]
    public void Money_is_rounded_and_never_mixes_currencies()
    {
        var price = Money.Of(12.345m, " eur ");
        Assert.Equal(12.35m, price.Amount);
        Assert.Equal("EUR", price.Currency);
        Assert.Equal(Money.Of(24.70m, "EUR"), price * 2);
        Assert.True(Money.Of(5, "EUR") < price);

        Assert.Throws<DomainException>(() => price + Money.Of(1, "XOF"));
        Assert.Throws<DomainException>(() => Money.Of(-1, "EUR"));
        Assert.Throws<DomainException>(() => Money.Of(1, "EURO"));
        Assert.Throws<DomainException>(() => Money.Of(5, "EUR") - price);
    }

    [Fact]
    public void Weight_is_rounded_to_100_grams_and_never_negative()
    {
        Assert.Equal(2.5m, Weight.Kilos(2.46m).Kg);
        Assert.Equal(Weight.Kilos(3), Weight.Kilos(1) + Weight.Kilos(2));
        Assert.Equal(Weight.Zero, Weight.Kilos(1) - Weight.Kilos(2));
        Assert.Throws<DomainException>(() => Weight.Kilos(-0.1m));
    }

    [Fact]
    public void Email_addresses_are_normalized_and_checked()
    {
        Assert.Equal("afi@exemple.test", EmailAddress.Parse(" Afi@Exemple.TEST ").Value);
        Assert.False(EmailAddress.IsValid("afi@exemple"));
        Assert.Throws<DomainException>(() => EmailAddress.Parse("pas une adresse"));
    }

    [Fact]
    public void Phone_numbers_are_normalized_and_checked()
    {
        Assert.Equal("+229 97 00 00 00", PhoneNumber.ParseOptional("+229 (97) 00-00-00")!.Value.Value);
        Assert.Null(PhoneNumber.ParseOptional("  "));
        Assert.Throws<DomainException>(() => PhoneNumber.ParseOptional("12"));
    }
}
