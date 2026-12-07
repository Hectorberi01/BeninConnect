using BeninConnect.Shared.Domain;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Services.Domain.Reviews;

/// <summary>Signalement d'un profil, d'une offre ou d'un avis (un par membre et par cible).</summary>
public sealed class ServiceReport
{
    public Guid Id { get; private set; }
    public ReportTarget TargetType { get; private set; }
    public Guid TargetId { get; private set; }
    public Guid AuthorId { get; private set; }
    public string Reason { get; private set; } = string.Empty;
    public DateTimeOffset CreatedAt { get; private set; }
    public bool Handled { get; private set; }
    public string? Decision { get; private set; }
    private ServiceReport() { }

    public static ServiceReport Create(
        ReportTarget target, 
        Guid targetId, 
        Guid authorId, 
        string reason, 
        DateTimeOffset now)
    {
        var text = (reason ?? string.Empty).Trim();
        if (text.Length is < 3 or > 500)
        {
            throw new DomainException("Motif du signalement : 3 à 500 caractères.");
        }

        return new ServiceReport { Id = Guid.CreateVersion7(now), TargetType = target, TargetId = targetId, AuthorId = authorId, Reason = text, CreatedAt = now };
    }

    public void Close(string decision) => (Handled, Decision) = (true, ServiceRules.Clean(decision, 200));
}
