namespace BeninConnect.Modules.AppVersionManagement.Domain.UpdateCampaigns;

public sealed class CampaignRecipient
{
    private CampaignRecipient()
    {
    }

    public Guid Id { get; private set; }
    public Guid CampaignId { get; private set; }
    public Guid UserId { get; private set; }
    public string Platform { get; private set; } = default!;
    public string CurrentVersion { get; private set; } = default!;
    public string TargetVersion { get; private set; } = default!;
    public bool Required { get; private set; }
    public RecipientStatus Status { get; private set; }
    public DateTimeOffset? NotifiedAt { get; private set; }

    public static CampaignRecipient For(Guid userId, string platform, string currentVersion, string targetVersion, bool required) => new()
    {
        Id = Guid.NewGuid(), UserId = userId, Platform = platform, CurrentVersion = currentVersion, TargetVersion = targetVersion, Required = required,
    };

    internal void AttachTo(Guid campaignId) => CampaignId = campaignId;

    public void Mark(RecipientStatus status, DateTimeOffset now) => (Status, NotifiedAt) = (status, status == RecipientStatus.Sent ? now : NotifiedAt);
}
