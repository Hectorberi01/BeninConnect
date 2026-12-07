using System.Net;
using BeninConnect.Modules.Identity.Application;
using Microsoft.Extensions.Logging;

namespace BeninConnect.Modules.Identity.Infrastructure;

/// <summary>Développement : l'email est écrit dans les journaux (le code y est lisible).</summary>
public sealed class LogEmailSender(ILogger<LogEmailSender> logger) : IEmailSender
{
    public Task SendAsync(string to, string subject, string textBody, CancellationToken ct)
    {
        logger.LogInformation("Email (non envoyé) à {To} : {Subject}\n{Body}", to, subject, textBody);
        return Task.CompletedTask;
    }
}
