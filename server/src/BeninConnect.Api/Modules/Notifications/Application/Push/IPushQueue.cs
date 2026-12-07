namespace BeninConnect.Modules.Notifications.Application;

public interface IPushQueue
{
    void Enqueue(PushRequest request);
}
