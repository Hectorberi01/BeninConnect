using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Notifications.Domain.Notifications;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Notifications.Application.Commands;

public sealed record RegisterPushDeviceCommand(string Token, string Platform, IReadOnlyList<NotificationCategory>? MutedCategories) : ICommand<bool>, IValidatable
{
    public IEnumerable<(string, string)> Validate()
    {
        if (!PushDevice.IsValidToken(Token))
        {
            yield return (nameof(Token), "Jeton de notification invalide.");
        }

        if (Platform is not ("ios" or "android"))
        {
            yield return (nameof(Platform), "Plateforme attendue : ios ou android.");
        }
    }
}

public sealed record UnregisterPushDeviceCommand(string Token) : ICommand<bool>;
