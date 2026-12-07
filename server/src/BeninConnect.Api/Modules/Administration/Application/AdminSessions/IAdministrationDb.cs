using BeninConnect.Modules.Administration.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Administration.Domain.AdminUsers;

namespace BeninConnect.Modules.Administration.Application.AdminSessions;

public interface IAdministrationDb : IModuleDb
{
    DbSet<AdminUser> AdminUsers { get; }
    DbSet<AuditEntry> AuditEntries { get; }
    DbSet<HomeBanner> Banners { get; }
}
