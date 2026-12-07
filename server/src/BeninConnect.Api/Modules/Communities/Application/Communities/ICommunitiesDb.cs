using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Communities.Application;

public interface ICommunitiesDb : IModuleDb
{
    DbSet<Community> Communities { get; }
}
