using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.AdminJobs;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Dtos;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.Queries;

public sealed record GetJobsAdminOverviewQuery : IQuery<JobsAdminOverviewDto>;

public sealed record GetAdminJobOffersQuery(AdminOfferView View, string? Q, JobSource? Source, int Skip = 0, int Take = 25)
    : IQuery<PagedResult<AdminJobOfferDto>>;

public sealed record GetAdminJobOfferQuery(Guid Id) : IQuery<AdminJobOfferDetailDto>;

/// <summary>Aperçu de la console : exactement la liste et la fiche des membres (sans favoris).</summary>
public sealed record PreviewJobsQuery(JobSearchQuery Search) : IQuery<JobPageDto>;

public sealed record PreviewJobQuery(Guid Id) : IQuery<JobOfferDto>;

public sealed record PreviewJobFiltersQuery : IQuery<JobFiltersDto>;
