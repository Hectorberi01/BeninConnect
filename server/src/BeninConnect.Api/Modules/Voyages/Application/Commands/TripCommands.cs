using System.Text;
using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Domain.ValueObjects;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Commands;

public sealed record PublishTripCommand(TripDetails Details) : ICommand<TripDetailDto>;

public sealed record UpdateTripCommand(Guid Id, TripDetails Details) : ICommand<TripDetailDto>;

public sealed record CancelTripCommand(Guid Id) : ICommand<TripDetailDto>;
