using BeninConnect.Modules.Jobs.Domain;
using Microsoft.EntityFrameworkCore;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Domain.Offer;

namespace BeninConnect.Modules.Jobs.Application.Abstractions;

public interface IJobsDb : IModuleDb
{
    DbSet<JobOffer> Offers { get; }

    DbSet<JobOfferReport> Reports { get; }

    DbSet<JobOfferFavorite> Favorites { get; }

    DbSet<JobSourceConfig> Sources { get; }

    DbSet<JobSettings> Settings { get; }
}
