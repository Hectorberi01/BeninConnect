using System.Net;
using BeninConnect.Modules.Identity.Application;
using Microsoft.Extensions.Logging;
using BeninConnect.Modules.Identity.Application.Abstractions;

namespace BeninConnect.Modules.Identity.Infrastructure.EmailSenders;

/// <summary>Développement : l'email est écrit dans les journaux (le code y est lisible).</summary>
public sealed class LogEmailSender(ILogger<LogEmailSender> logger) : IEmailSender
{
    public Task SendAsync(string to, string subject, string textBody, CancellationToken ct)
    {
        logger.LogInformation("Email (non envoyé) à {To} : {Subject}\n{Body}", to, subject, textBody);
        return Task.CompletedTask;
    }
}
