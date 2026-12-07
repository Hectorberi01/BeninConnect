using BeninConnect.Modules.Notifications.Application;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

namespace BeninConnect.Modules.Notifications.Infrastructure;

public sealed class LogPushSender(ILogger<LogPushSender> logger) : IPushSender
{
    public Task<IReadOnlyList<string>> SendAsync(IReadOnlyList<PushMessage> messages, CancellationToken ct)
    {
        foreach (var m in messages)
        {
            logger.LogInformation("Push (non envoyé) vers {Token} : {Title} — {Body}", m.Token, m.Title, m.Body);
        }

        return Task.FromResult<IReadOnlyList<string>>([]);
    }
}
