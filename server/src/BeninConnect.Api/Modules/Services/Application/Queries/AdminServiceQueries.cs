using BeninConnect.Modules.Services.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Services.Application.Dtos;
using BeninConnect.Modules.Services.Domain.Enums;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Services.Application.Queries;

public sealed record GetServicesOverviewQuery : IQuery<ServicesOverviewDto>;

public sealed record GetServicesStatsQuery : IQuery<ServicesStatsDto>;

public sealed record GetAdminProvidersQuery(ProviderView View, string? Q, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminProviderDto>>;

public sealed record GetAdminProviderQuery(Guid Id) : IQuery<AdminProviderDetailDto>;

public sealed record GetAdminOfferingsQuery(ModerationView View, string? Q, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminOfferingDto>>;

public sealed record GetAdminReviewsQuery(ModerationView View, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminReviewDto>>;

public sealed record GetAdminServiceReportsQuery(bool Handled, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminReportDto>>;

public sealed record GetAdminDocumentsQuery(DocumentStatus Status, int Skip = 0, int Take = 25) : IQuery<PagedResult<AdminDocumentDto>>;

public sealed record GetDocumentFileQuery(Guid Id) : IQuery<DocumentFile>;

public sealed record GetAdminCategoriesQuery : IQuery<IReadOnlyList<CategoryDto>>;
