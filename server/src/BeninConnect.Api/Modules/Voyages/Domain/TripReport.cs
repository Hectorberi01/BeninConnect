using BeninConnect.Modules.Voyages.Domain.Enums;

namespace BeninConnect.Modules.Voyages.Domain;

/// <summary>Signalement d'un trajet, d'une réservation ou d'un avis (un par membre et par cible).</summary>
public sealed class TripReport
{
    public Guid Id { get; private set; }
    public VoyageReportTarget TargetType { get; private set; }
    public Guid TargetId { get; private set; }
    public Guid AuthorId { get; private set; }
    public string Reason { get; private set; } = string.Empty;
    public DateTimeOffset CreatedAt { get; private set; }
    public bool Handled { get; private set; }
    public string? Decision { get; private set; }
    private TripReport() { }
    public static TripReport Create(
        VoyageReportTarget target, 
        Guid targetId, 
        Guid authorId, 
        string reason, 
        DateTimeOffset now) =>
        new()
        {
            Id = Guid.CreateVersion7(now),
            TargetType = target,
            TargetId = targetId,
            AuthorId = authorId,
            Reason = VoyageRules.Reason(reason),
            CreatedAt = now
        };

    public void Close(string decision)
    {
        Handled = true;
        Decision = decision;
    }
}
