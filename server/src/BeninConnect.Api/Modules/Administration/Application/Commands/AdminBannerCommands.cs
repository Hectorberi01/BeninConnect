using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Administration.Application.Commands;

public sealed record CreateBannerCommand(BannerInput Input) : ICommand<BannerDto>;

public sealed record UpdateBannerCommand(Guid Id, BannerInput Input) : ICommand<BannerDto>;

public sealed record DeleteBannerCommand(Guid Id) : ICommand<bool>;

/// <summary>Ordre d'affichage : tous les identifiants, du premier au dernier.</summary>
public sealed record ReorderBannersCommand(IReadOnlyList<Guid> Ids) : ICommand<IReadOnlyList<BannerDto>>;

public sealed record UploadBannerImageCommand(Stream Content, long Length) : ICommand<BannerImageDto>;
