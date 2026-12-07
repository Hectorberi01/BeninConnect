using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Modules.Services.Domain.Reviews;

namespace BeninConnect.Modules.Services.Application.Abstractions;

public interface IServicesDb : IModuleDb
{
    DbSet<ServiceCategory> Categories { get; }

    DbSet<ProviderProfile> Providers { get; }

    DbSet<ProviderDocument> Documents { get; }

    DbSet<ServiceOffering> Offerings { get; }

    DbSet<ServiceRequest> Requests { get; }

    DbSet<Review> Reviews { get; }

    DbSet<ServiceReport> Reports { get; }

    DbSet<ProviderFavorite> Favorites { get; }

    DbSet<ServicesSettings> Settings { get; }
}
