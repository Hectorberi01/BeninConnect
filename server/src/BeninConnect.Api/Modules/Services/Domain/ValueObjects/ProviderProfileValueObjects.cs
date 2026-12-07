namespace BeninConnect.Modules.Services.Domain;

/// <summary>Données du profil saisies par le prestataire.</summary>
public sealed record ProviderDetails(
    string DisplayName, 
    string? Bio, 
    string? PhotoPath, 
    string? Phone, 
    bool PhoneIsPublic, 
    ContactPreference ContactPreference,
    LegalStatus LegalStatus, 
    string? Siret, 
    string? Ifu, 
    string Country, 
    string City, 
    string? PostalCode, 
    double Latitude, 
    double Longitude,
    int ServiceRadiusKm, 
    bool ServesAtHome, 
    bool HasPremises);
