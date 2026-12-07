using System.Text;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed record PublishTripCommand(TripDetails Details) : ICommand<TripDetailDto>;

public sealed record UpdateTripCommand(Guid Id, TripDetails Details) : ICommand<TripDetailDto>;

public sealed record CancelTripCommand(Guid Id) : ICommand<TripDetailDto>;
