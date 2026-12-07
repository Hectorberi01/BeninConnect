using BeninConnect.Modules.Administration.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Administration.Application;

public interface IAdministrationDb : IModuleDb
{
    DbSet<AdminUser> AdminUsers { get; }
    DbSet<AuditEntry> AuditEntries { get; }
    DbSet<HomeBanner> Banners { get; }
}
