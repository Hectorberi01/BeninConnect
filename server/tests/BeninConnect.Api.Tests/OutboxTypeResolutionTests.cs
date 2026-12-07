using BeninConnect.Modules.Identity.Contracts;
using BeninConnect.Shared.Infrastructure.Outbox;
using BeninConnect.Modules.Identity.Contracts.Events;

namespace BeninConnect.Api.Tests;

/// <summary>Un message enregistré avant un changement de namespace reste distribuable.</summary>
public sealed class OutboxTypeResolutionTests
{
    [Fact]
    public void A_message_saved_under_an_old_namespace_is_still_read()
    {
        var userId = Guid.NewGuid();
        var message = OutboxMessage.Create(typeof(MemberDeleted), OutboxDispatch.Serialize(new MemberDeleted(userId)), DateTimeOffset.UtcNow);
        typeof(OutboxMessage).GetProperty(nameof(OutboxMessage.Type))!.SetValue(message, "BeninConnect.Modules.Identity.Ancien.MemberDeleted");

        Assert.Equal(new MemberDeleted(userId), OutboxDispatch.Deserialize(message));
    }
}
