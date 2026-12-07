using BeninConnect.Modules.Administration.Application;
using BeninConnect.Modules.Administration.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.JsonWebTokens;

namespace BeninConnect.Modules.Administration.Infrastructure.AdminInfrastructure;

/// <summary>Connexion et nom de la base, lus par le DbContext du module.</summary>
public sealed class DatabaseStatus(AdministrationDbContext db) : IDatabaseStatus
{
    public string DatabaseName => db.Database.GetDbConnection().Database;

    public Task<bool> CanConnectAsync(CancellationToken ct) => db.Database.CanConnectAsync(ct);
}
