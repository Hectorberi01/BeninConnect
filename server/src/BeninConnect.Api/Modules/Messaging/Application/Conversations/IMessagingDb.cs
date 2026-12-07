using BeninConnect.Modules.Messaging.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Messaging.Application.Conversations;

public interface IMessagingDb : IModuleDb
{
    DbSet<Conversation> Conversations { get; }
    DbSet<Message> Messages { get; }
}
