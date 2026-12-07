using System.Text;
using BeninConnect.Modules.Jobs.Domain;
using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Domain.Enums;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.Queries;

public sealed record JobSearchQuery(
    string? Q, string? Country, string? Department, ContractType? Contract, bool? Remote, JobSource? Source, string? Cursor, int Take = 20)
    : IQuery<JobPageDto>;

public sealed record GetJobOfferQuery(Guid Id) : IQuery<JobOfferDto>;

public sealed record GetJobFiltersQuery : IQuery<JobFiltersDto>;

public sealed record GetFavoriteJobsQuery : IQuery<IReadOnlyList<JobOfferSummaryDto>>;
