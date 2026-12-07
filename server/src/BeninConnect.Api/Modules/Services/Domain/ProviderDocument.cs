using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Domain;

/// <summary>Justificatif privé (pièce d'identité, diplôme, inscription au registre), vu seulement par l'équipe.</summary>
public sealed class ProviderDocument
{
    public Guid Id { get; private set; }
    public Guid ProviderId { get; private set; }
    public DocumentKind Kind { get; private set; }

    /// <summary>Pièce jointe privée du module Media (jamais d'URL publique).</summary>
    public string FileName { get; private set; } = string.Empty;
    public string OriginalName { get; private set; } = string.Empty;
    public string ContentType { get; private set; } = string.Empty;
    public long Size { get; private set; }
    public DocumentStatus Status { get; private set; }
    public string? ReviewNote { get; private set; }
    public DateTimeOffset UploadedAt { get; private set; }
    public DateTimeOffset? ReviewedAt { get; private set; }
    private ProviderDocument() { }
    public static ProviderDocument Create(
        Guid providerId, 
        DocumentKind kind, 
        string fileName, 
        string originalName, 
        string contentType, 
        long size,
        DateTimeOffset now) => new()
    {
        Id = Guid.CreateVersion7(now),
        ProviderId = providerId,
        Kind = kind,
        FileName = fileName,
        OriginalName = ServiceRules.Clean(string.IsNullOrWhiteSpace(originalName) ? "justificatif" : Path.GetFileName(originalName), 150),
        ContentType = contentType,
        Size = size,
        Status = DocumentStatus.Pending,
        UploadedAt = now
    };

    public void Approve(DateTimeOffset now) => Decide(DocumentStatus.Approved, null, now);

    /// <summary>Un justificatif validé fonde le badge « Pro vérifié » : il ne se supprime pas.</summary>
    public void EnsureDeletable()
    {
        if (Status == DocumentStatus.Approved)
        {
            throw new DomainException("Un justificatif validé ne peut pas être supprimé.");
        }
    }

    public void Reject(string reason, DateTimeOffset now)
    {
        var text = (reason ?? string.Empty).Trim();
        Decide(DocumentStatus.Rejected, text.Length is >= 3 and <= 500 ? text : throw new DomainException("Indiquez le motif du refus."), now);
    }

    private void Decide(DocumentStatus status, string? note, DateTimeOffset now)
    {
        if (Status != DocumentStatus.Pending)
        {
            throw new DomainException("Ce justificatif a déjà été traité.");
        }

        (Status, ReviewNote, ReviewedAt) = (status, note, now);
    }
}
