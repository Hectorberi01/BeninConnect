using BeninConnect.Modules.Identity.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Identity.Application.Abstractions;

public interface IIdentityDb : IModuleDb
{
    DbSet<User> Users { get; }
    DbSet<UserBlock> Blocks { get; }
}
