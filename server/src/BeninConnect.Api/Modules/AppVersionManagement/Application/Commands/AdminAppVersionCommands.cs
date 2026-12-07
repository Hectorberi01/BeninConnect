using BeninConnect.Shared.Application;
using BeninConnect.Modules.AppVersionManagement.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.AppVersionManagement.Application.Commands;

public sealed record UpdateReleaseCommand(string Platform, string? LatestVersion, string? MinimumSupportedVersion, string StoreUrl) : ICommand<ReleaseDto>;

/// <summary>Détection immédiate (même traitement que la tâche quotidienne) ; null : aucun membre à relancer.</summary>
public sealed record DetectOutdatedCommand : ICommand<CampaignDto?>;

public sealed record ApproveCampaignCommand(Guid Id, bool SendPush, bool SendEmail) : ICommand<CampaignDto>;

public sealed record RejectCampaignCommand(Guid Id, string? Reason) : ICommand<CampaignDto>;
