using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Modules.Services.Domain.ValueObjects;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Domain;

/// <summary>Prestation proposée par un prestataire (portfolio de 8 photos au plus).</summary>
public sealed class ServiceOffering
{
    private ServiceOffering()
    {
    }

    public Guid Id { get; private set; }
    public Guid ProviderId { get; private set; }
    public Guid CategoryId { get; private set; }
    public string Title { get; private set; } = string.Empty;
    public string Description { get; private set; } = string.Empty;
    public PriceType PriceType { get; private set; }
    public decimal? PriceAmount { get; private set; }
    public string Currency { get; private set; } = "EUR";

    /// <summary>null : sur devis.</summary>
    public Money? Price => PriceAmount is { } amount ? Money.Of(amount, Currency) : null;

    public int? DurationMinutes { get; private set; }
    public IReadOnlyList<string> Images { get; private set; } = new List<string>();
    public bool IsActive { get; private set; }
    public HiddenReason HiddenReason { get; private set; }
    public string? AlertKeyword { get; private set; }
    public string? ModerationNote { get; private set; }
    public int ReportCount { get; private set; }
    public DateTimeOffset CreatedAt { get; private set; }
    public DateTimeOffset UpdatedAt { get; private set; }

    public bool IsHidden => HiddenReason != HiddenReason.None;

    public bool IsListed => IsActive && !IsHidden;

    public bool NeedsReview => HiddenReason is HiddenReason.AlertKeyword or HiddenReason.Reports;

    public static ServiceOffering Create(Guid providerId, OfferingDetails details, string currency, DateTimeOffset now)
    {
        var offering = new ServiceOffering { Id = Guid.CreateVersion7(now), ProviderId = providerId, CreatedAt = now };
        offering.Update(details, currency, now);
        return offering;
    }

    public void Update(OfferingDetails d, string currency, DateTimeOffset now)
    {
        var title = (d.Title ?? string.Empty).Trim();
        if (title.Length is < 3 or > 100)
        {
            throw new DomainException("Titre de l'offre : 3 à 100 caractères.");
        }

        var description = (d.Description ?? string.Empty).Trim();
        if (description.Length > 3000)
        {
            throw new DomainException("Description : 3 000 caractères au plus.");
        }

        if (d.PriceType != PriceType.Quote && d.PriceAmount is not > 0)
        {
            throw new DomainException("Indiquez un prix, ou choisissez « Sur devis ».");
        }

        if (d.PriceAmount is > 1_000_000_000)
        {
            throw new DomainException("Prix trop élevé.");
        }

        if (d.DurationMinutes is < 5 or > 24 * 60 * 30)
        {
            throw new DomainException("Durée invalide.");
        }

        var images = d.Images.Where(i => !string.IsNullOrWhiteSpace(i)).Distinct().ToList();
        if (images.Count > ServiceRules.MaxImages)
        {
            throw new DomainException($"{ServiceRules.MaxImages} photos au plus par offre.");
        }

        CategoryId = d.CategoryId;
        Title = title;
        Description = description;
        PriceType = d.PriceType;
        var price = d.PriceType == PriceType.Quote ? (Money?)null : Money.Of(d.PriceAmount!.Value, currency);
        PriceAmount = price?.Amount;
        Currency = Money.NormalizeCurrency(currency);
        DurationMinutes = d.DurationMinutes;
        Images = images;
        IsActive = d.IsActive;
        UpdatedAt = now;
    }

    /// <summary>Contenu modifié : s'il était masqué par un mot-clé, nouvelle vérification au prochain filtrage.</summary>
    public void ClearAlert()
    {
        if (HiddenReason == HiddenReason.AlertKeyword)
        {
            (HiddenReason, AlertKeyword) = (HiddenReason.None, null);
        }
    }

    public void FlagAlert(string keyword) => (HiddenReason, AlertKeyword) = (HiddenReason.AlertKeyword, ServiceRules.Clean(keyword, 100));

    public bool AddReport(int threshold)
    {
        ReportCount++;
        if (IsHidden || ReportCount < Math.Max(1, threshold))
        {
            return false;
        }

        HiddenReason = HiddenReason.Reports;
        return true;
    }

    public void Hide(string reason) =>
        (HiddenReason, ModerationNote) = (HiddenReason.Admin, ServiceRules.Clean(reason, 500));

    public void Show() => (HiddenReason, AlertKeyword, ModerationNote, ReportCount) = (HiddenReason.None, null, null, 0);
}
