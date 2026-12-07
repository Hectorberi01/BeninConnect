using BeninConnect.Modules.Notifications.Application.Dtos;

namespace BeninConnect.Modules.Notifications.Application.Push;

public interface IPushQueue
{
    void Enqueue(PushRequest request);
}
