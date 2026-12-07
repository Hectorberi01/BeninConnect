using BeninConnect.Shared.Domain;
using BeninConnect.Shared.Domain.DomainErrors;

namespace BeninConnect.Modules.Moderation.Domain.Reports;

/// <summary>Signalement d'un contenu ou d'un membre par un membre, traité par la modération.</summary>
public sealed class Report
{
    public const int MaxDetails = 500;
    public const int MaxResolution = 500;

    private Report()
    {
    }

    public Guid Id { get; private set; }
    public Guid ReporterId { get; private set; }
    public ReportTargetType TargetType { get; private set; }
    public Guid TargetId { get; private set; }
    public ReportReason Reason { get; private set; }
    public string Details { get; private set; } = string.Empty;
    public ReportStatus Status { get; private set; }
    public DateTimeOffset CreatedAt { get; private set; }
    public DateTimeOffset? ClosedAt { get; private set; }
    public Guid? ClosedByAdminId { get; private set; }
    public string Resolution { get; private set; } = string.Empty;

    /// <param name="targetOwnerId">Auteur ou propriétaire de la cible : on ne signale pas son propre contenu.</param>
    public static Report Create(Guid id, Guid reporterId, ReportTargetType target, Guid targetId, Guid targetOwnerId, ReportReason reason, string? details,
        DateTimeOffset now)
    {
        if (targetOwnerId == reporterId)
        {
            throw new DomainException("Vous ne pouvez pas signaler votre propre contenu.");
        }

        var text = details?.Trim() ?? string.Empty;
        if (text.Length > MaxDetails)
        {
            throw new DomainException($"Le détail ne doit pas dépasser {MaxDetails} caractères.");
        }

        return new Report
        {
            Id = id, ReporterId = reporterId, TargetType = target, TargetId = targetId, Reason = reason, Details = text,
            Status = ReportStatus.Open, CreatedAt = now
        };
    }

    /// <summary>À appeler AVANT d'appliquer une décision ailleurs (masquer, supprimer, suspendre) : un signalement traité ne l'est qu'une fois.</summary>
    public void EnsureOpen()
    {
        if (Status != ReportStatus.Open)
        {
            throw new DomainException("Ce signalement est déjà traité.");
        }
    }

    /// <summary>Clôt le signalement : classé sans suite pour Dismiss, traité sinon. Résolution tronquée à MaxResolution.</summary>
    public void Resolve(ReportDecision decision, Guid adminId, string resolution, DateTimeOffset now)
    {
        EnsureOpen();
        var text = resolution.Trim();
        Status = decision == ReportDecision.Dismiss ? ReportStatus.Dismissed : ReportStatus.Resolved;
        ClosedByAdminId = adminId;
        Resolution = text.Length <= MaxResolution ? text : text[..MaxResolution].TrimEnd();
        ClosedAt = now;
    }
}
