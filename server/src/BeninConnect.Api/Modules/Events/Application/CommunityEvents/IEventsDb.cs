using BeninConnect.Modules.Events.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Events.Domain.CommunityEvents;

namespace BeninConnect.Modules.Events.Application.CommunityEvents;

public interface IEventsDb : IModuleDb
{
    DbSet<CommunityEvent> Events { get; }
}
