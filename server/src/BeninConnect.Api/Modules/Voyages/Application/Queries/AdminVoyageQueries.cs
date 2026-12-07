using BeninConnect.Shared.Application;

namespace BeninConnect.Modules.Voyages.Application;

public sealed record GetVoyagesSettingsQuery : IQuery<VoyagesSettingsDto>;

public sealed record GetVoyagesOverviewQuery : IQuery<VoyagesOverviewDto>;

public sealed record GetAdminTripsQuery(AdminTripView View, string? Q, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminTripDto>>;

public sealed record GetAdminTripQuery(Guid Id) : IQuery<AdminTripDetailDto>;

public sealed record GetDisputesQuery(bool Resolved, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminBookingDto>>;

public sealed record GetAdminVoyageReportsQuery(bool Handled, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminVoyageReportDto>>;
