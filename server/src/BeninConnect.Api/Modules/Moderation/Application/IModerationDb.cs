using BeninConnect.Modules.Moderation.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Moderation.Application;

public interface IModerationDb : IModuleDb
{
    DbSet<Report> Reports { get; }
}
