using BeninConnect.Shared.Application;
using BeninConnect.Modules.Messaging.Contracts.Dtos;

namespace BeninConnect.Modules.Messaging.Contracts;

public interface IMessagingModule
{
    Task<MemberMessagingStats> GetMemberStatsAsync(Guid userId, CancellationToken ct);

    Task<int> CountMessagesAsync(CancellationToken ct);

    Task<IReadOnlyList<DateTimeOffset>> GetMessageDatesAsync(DateTimeOffset since, CancellationToken ct);

    /// <summary>Message de senderId à recipientId (conversation directe créée au besoin) ; renvoie la conversation. notifyRecipient faux : pas de notification « message ».</summary>
    Task<Guid> SendDirectAsync(Guid senderId, Guid recipientId, string content, bool notifyRecipient, CancellationToken ct);
}
