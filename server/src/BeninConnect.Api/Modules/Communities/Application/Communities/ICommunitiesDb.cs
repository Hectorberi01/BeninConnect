using BeninConnect.Modules.Communities.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Communities.Domain.Communities;

namespace BeninConnect.Modules.Communities.Application.Communities;

public interface ICommunitiesDb : IModuleDb
{
    DbSet<Community> Communities { get; }
}
