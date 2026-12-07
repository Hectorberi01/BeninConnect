using System.Threading.Channels;
using BeninConnect.Modules.Notifications.Application;
using Microsoft.Extensions.Hosting;

namespace BeninConnect.Modules.Notifications.Infrastructure;

/// <summary>File en mémoire : les notifications créées pendant une requête partent juste après, en arrière-plan.</summary>
public sealed class ChannelPushQueue : IPushQueue
{
    private readonly Channel<PushRequest> _channel = Channel.CreateBounded<PushRequest>(
        new BoundedChannelOptions(10_000) { FullMode = BoundedChannelFullMode.DropOldest, SingleReader = true });

    public ChannelReader<PushRequest> Reader => _channel.Reader;

    public void Enqueue(PushRequest request) => _channel.Writer.TryWrite(request);
}
