using System.Security.Cryptography;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Modules.Voyages.Application.Commands;
using BeninConnect.Shared.Application.Common;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Bookings.Handlers;

public sealed class IssueDeliveryCodeHandler(IVoyagesDb db, IPasswordHasher hasher, ICurrentUser me, TimeProvider clock, BookingStore bookingStore) : IRequestHandler<IssueDeliveryCodeCommand, DeliveryCodeDto>
{
    public async Task<DeliveryCodeDto> Handle(IssueDeliveryCodeCommand c, CancellationToken ct)
    {
        var (trip, booking) = await bookingStore.LoadAsync(c.Id, ct);
        var code = RandomNumberGenerator.GetInt32(0, 1_000_000).ToString("D6");
        booking.SetDeliveryCode(me.Id, hasher.Hash(code), clock.GetUtcNow());
        await db.SaveChangesAsync(ct);
        var share = $"Code de remise BéninConnect : {code}. Donnez-le au voyageur seulement quand vous avez reçu le colis ({VoyagesFormat.Route(trip)}).";
        return new DeliveryCodeDto(code, share);
    }
}
