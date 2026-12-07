using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Commands;

public sealed record SetProviderFavoriteCommand(Guid ProviderId, bool Favorite) : ICommand<FavoriteDto>;
