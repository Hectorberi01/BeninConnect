using BeninConnect.Modules.Voyages.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Voyages.Application.Dtos;
using BeninConnect.Modules.Voyages.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Voyages.Application.Commands;

/// <summary>Afficher ou masquer le module dans l'application (rôles Admin et SuperAdmin).</summary>
public sealed record SetVoyagesEnabledCommand(bool Enabled) : ICommand<VoyagesSettingsDto>;

public sealed record HideTripCommand(Guid Id, string Reason) : ICommand<AdminTripDetailDto>;

public sealed record ShowTripCommand(Guid Id) : ICommand<AdminTripDetailDto>;

public sealed record ResolveDisputeCommand(Guid BookingId, DisputeOutcome Outcome, string Note) : ICommand<AdminBookingDto>;

public sealed record CloseVoyageReportCommand(Guid Id, string? Decision) : ICommand<AdminVoyageReportDto>;

public sealed record SetVoyageReviewVisibilityCommand(Guid Id, bool Visible, string? Reason) : ICommand<AdminVoyageReviewDto>;
