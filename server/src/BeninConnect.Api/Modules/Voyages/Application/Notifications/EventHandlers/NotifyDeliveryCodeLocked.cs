using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Abstractions;
using BeninConnect.Shared.Application.IntegrationEvents;

namespace BeninConnect.Modules.Voyages.Application.Notifications.EventHandlers;

public sealed class NotifyDeliveryCodeLocked(VoyagesNotifier notifier) : IDomainEventHandler<DeliveryCodeLocked>
{
    public Task Handle(DeliveryCodeLocked e, CancellationToken ct) =>
        notifier.NotifyAsync(e.Booking.SenderId, "Code de remise bloqué",
            "Trop d'essais erronés : générez un nouveau code et transmettez-le à votre destinataire.", e.Booking.ConversationId, ct);
}
