using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed class NotifyDeliveryCodeLocked(VoyagesNotifier notifier) : IDomainEventHandler<DeliveryCodeLocked>
{
    public Task Handle(DeliveryCodeLocked e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Booking.SenderId, "Code de remise bloqué",
            "Trop d'essais erronés : générez un nouveau code et transmettez-le à votre destinataire.", e.Booking.ConversationId, ct);
}
