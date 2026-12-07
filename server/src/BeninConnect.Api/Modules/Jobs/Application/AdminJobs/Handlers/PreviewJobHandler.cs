using BeninConnect.Shared.Application;
using BeninConnect.Modules.Jobs.Application.Abstractions;
using BeninConnect.Modules.Jobs.Application.Dtos;
using BeninConnect.Modules.Jobs.Application.MemberJobs;
using BeninConnect.Modules.Jobs.Application.Queries;
using BeninConnect.Shared.Application.Mediator;

namespace BeninConnect.Modules.Jobs.Application.AdminJobs.Handlers;

public sealed class PreviewJobHandler(IJobsDb db) : IRequestHandler<PreviewJobQuery, JobOfferDto>
{
    public async Task<JobOfferDto> Handle(PreviewJobQuery request, CancellationToken ct) =>
        JobQueries.Detail(await JobQueries.FindReadableAsync(db.Offers, request.Id, ct), false, false);
}
