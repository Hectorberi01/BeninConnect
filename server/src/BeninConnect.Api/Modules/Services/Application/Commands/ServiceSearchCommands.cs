using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Services.Application;

public sealed record SetProviderFavoriteCommand(Guid ProviderId, bool Favorite) : ICommand<FavoriteDto>;
