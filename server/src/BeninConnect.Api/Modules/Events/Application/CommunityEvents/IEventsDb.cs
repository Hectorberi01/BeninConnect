using BeninConnect.Modules.Events.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Events.Application;

public interface IEventsDb : IModuleDb
{
    DbSet<CommunityEvent> Events { get; }
}
