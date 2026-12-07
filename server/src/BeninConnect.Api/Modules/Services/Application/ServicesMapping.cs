using BeninConnect.Modules.Services.Domain;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;

namespace BeninConnect.Modules.Services.Application;

public static class ServicesMapping
{
    public static OfferingDto ToDto(this ServiceOffering o, IReadOnlyDictionary<Guid, ServiceCategory> categories) =>
        new(o.Id, o.CategoryId, categories.TryGetValue(o.CategoryId, out var c) ? c.Name : "Service", c?.RequiresQualification ?? false,
            o.Title, o.Description, o.PriceType, o.PriceAmount, o.Currency, o.DurationMinutes, o.Images, o.IsActive, o.HiddenReason, o.AlertKeyword);

    public static DocumentDto ToDto(this ProviderDocument d) =>
        new(d.Id, d.Kind, d.OriginalName, d.ContentType, d.Size, d.Status, d.ReviewNote, d.UploadedAt, d.ReviewedAt);

    public static MyProviderDto ToMine(this ProviderProfile p, IReadOnlyList<OfferingDto> offerings, IReadOnlyList<DocumentDto> documents) =>
        new(p.Id, p.Status, p.ReviewNote, p.DisplayName, p.Bio, p.PhotoPath, p.Phone, p.PhoneIsPublic, p.ContactPreference, p.LegalStatus, p.Siret, p.Ifu,
            p.Country, p.City, p.PostalCode, p.Latitude, p.Longitude, p.ServiceRadiusKm, p.ServesAtHome, p.HasPremises, p.QualificationDeclared,
            p.VerificationLevel, p.HiddenReason, p.RatingAverage, p.RatingCount, p.ResponseRate, p.MedianResponseMinutes, p.Currency, offerings,
            documents);
}
