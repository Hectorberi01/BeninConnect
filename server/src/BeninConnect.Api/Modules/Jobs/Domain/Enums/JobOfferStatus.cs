namespace BeninConnect.Modules.Jobs.Domain.Enums;

public enum JobOfferStatus
{
    Active,
    Expired,

    /// <summary>Masquée : un réimport ne la réaffiche JAMAIS.</summary>
    Hidden
}
