using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Application.Abstractions;
using BeninConnect.Modules.Services.Application.Commands;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Modules.Services.Domain.Reviews;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Search.Handlers;

public sealed class SetProviderFavoriteHandler(IServicesDb db, ICurrentUser me, TimeProvider clock) : IRequestHandler<SetProviderFavoriteCommand, FavoriteDto>
{
    public async Task<FavoriteDto> Handle(SetProviderFavoriteCommand request, CancellationToken ct)
    {
        var existing = await db.Favorites.FirstOrDefaultAsync(f => f.UserId == me.Id && f.ProviderId == request.ProviderId, ct);
        if (request.Favorite && existing is null)
        {
            if (!await db.Providers.AnyAsync(p => p.Id == request.ProviderId && p.Status == ProviderStatus.Active, ct))
            {
                throw new NotFoundException("Prestataire");
            }

            db.Favorites.Add(ProviderFavorite.Create(me.Id, request.ProviderId, clock.GetUtcNow()));
        }
        else if (!request.Favorite && existing is not null)
        {
            db.Favorites.Remove(existing);
        }

        await db.SaveChangesAsync(ct);
        return new FavoriteDto(request.ProviderId, request.Favorite);
    }
}
