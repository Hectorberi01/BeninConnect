using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using Microsoft.EntityFrameworkCore;

namespace BeninConnect.Modules.Voyages.Application.Abstractions;

public interface IVoyagesDb : IModuleDb
{
    DbSet<Trip> Trips { get; }

    /// <summary>Lecture seule : une réservation se modifie par son trajet (Trip).</summary>
    IQueryable<Booking> Bookings { get; }

    DbSet<TripReview> Reviews { get; }

    DbSet<RouteAlert> Alerts { get; }

    DbSet<TripReport> Reports { get; }

    DbSet<VoyagesSettings> Settings { get; }
}
