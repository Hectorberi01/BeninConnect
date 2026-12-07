using BeninConnect.Modules.Notifications.Application;
using BeninConnect.Modules.Notifications.Domain;
using BeninConnect.Modules.Notifications.Application.Dtos;
using BeninConnect.Modules.Notifications.Application.Push;
using BeninConnect.Modules.Notifications.Infrastructure.PushInfrastructure;

namespace BeninConnect.Modules.Notifications.Infrastructure;

/// <summary>Jetons Expo (app Expo) vers Expo, autres jetons (app Flutter) vers FCM.</summary>
public sealed class RoutingPushSender(ExpoPushSender expo, FcmPushSender fcm) : IPushSender
{
    public async Task<IReadOnlyList<string>> SendAsync(IReadOnlyList<PushMessage> messages, CancellationToken ct)
    {
        var (expoMessages, fcmMessages) = Split(messages);
        var invalid = new List<string>();
        if (expoMessages.Count > 0)
        {
            invalid.AddRange(await expo.SendAsync(expoMessages, ct));
        }

        if (fcmMessages.Count > 0)
        {
            invalid.AddRange(await fcm.SendAsync(fcmMessages, ct));
        }

        return invalid;
    }

    public static (List<PushMessage> Expo, List<PushMessage> Fcm) Split(IEnumerable<PushMessage> messages)
    {
        var expo = new List<PushMessage>();
        var fcm = new List<PushMessage>();
        foreach (var m in messages)
        {
            (PushDevice.IsExpoToken(m.Token) ? expo : fcm).Add(m);
        }

        return (expo, fcm);
    }
}
