namespace BeninConnect.Modules.AppVersionManagement.Domain.UpdateCampaigns;

public enum CampaignStatus
{
    /// <summary>Préparée par la détection : attend la validation d'un administrateur.</summary>
    PendingApproval,
    Approved,
    Sent,
    Rejected,

    /// <summary>Remplacée par une détection plus récente avant validation.</summary>
    Superseded
}
